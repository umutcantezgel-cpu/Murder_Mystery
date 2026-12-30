import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../stil/schriften.dart';
import '../kopfhoerer_spiel.dart';
import 'geraet.dart' show maleSchraube, maleText;
import 'kopfhoerer_orte.dart';
import 'mischpult.dart' show Mischpult;
import 'stift.dart';

/// Oben oder links die Orte, an denen die Mikrofone hängen, daneben Kopfhörer, Nadel und Knopf, darunter das Pult mit den Reglern.
class Hoerplan {
  Hoerplan(Rect frei, this.g, this.s) : hoch = g.height > g.width * 0.9 {
    final n = s.kanaele.length, m = s.bilder.length;
    late final Rect feld;
    if (hoch) {
      final unten = g.height * 0.795, ph = math.min(28.0, (unten - frei.top) * 0.4);
      pult = Rect.fromLTRB(0.8, unten - ph, g.width - 0.8, unten);
      geraet = Rect.fromLTRB(0.8, pult.top - 11, g.width - 0.8, pult.top - 0.6);
      feld = Rect.fromLTRB(0.8, frei.top - 0.6, g.width - 0.8, geraet.top - 0.6);
    } else {
      final o = math.max(10.4, frei.top - 0.5), x = g.width * 0.455;
      feld = Rect.fromLTRB(1.2, o, x, g.height * 0.8);
      geraet = Rect.fromLTRB(x + 1.4, o, g.width - 10.2, o + 10.6);
      pult = Rect.fromLTRB(geraet.left, geraet.bottom + 0.8, geraet.right, g.height - 2.6);
    }
    // Die Bilder.
    final reihen = m <= 2 || feld.height < 21 ? [m] : [m ~/ 2, m - m ~/ 2], h = feld.height / reihen.length;
    var k = 0;
    for (final (z, j) in reihen.indexed) {
      final w = feld.width / j;
      for (var i = 0; i < j; i++, k++) {
        final r = Rect.fromLTWH(feld.left + i * w, feld.top + z * h, w, h).deflate(0.35);
        zellen.add(r);
        orte.add(Rect.fromLTRB(r.left, r.top, r.right, r.bottom - 3.3));
        daheim.add((mitte: Offset(r.center.dx, r.bottom - 1.6), lang: math.min(w - 1.2, 17), dreh: 0));
      }
    }
    // Kopfhörer, Nadel, Knopf.
    final mass = geraet.height / 10.4;
    nadelfeld = Rect.fromLTWH(geraet.left, geraet.top, math.min(20 * mass, geraet.width * 0.38), geraet.height);
    knopf = Offset(nadelfeld.right + 5.2 * mass, geraet.center.dy - 0.3);
    knopfradius = 3.7 * mass;
    kopf = Rect.fromCenter(center: Offset(geraet.right - 8 * mass, geraet.center.dy), width: 14.5 * mass, height: 10 * mass);
    park = Offset((knopf.dx + knopfradius + kopf.left) / 2 + 0.4, geraet.center.dy - 0.6);
    // Die Regler.
    final w = math.min((pult.width - 1.2) / n, 14.0), l = pult.center.dx - w * n / 2;
    radius = math.min(2.3, w * 0.24);
    for (var i = 0; i < n; i++) {
      final r = Rect.fromLTRB(l + i * w, pult.top + 0.6, l + (i + 1) * w, pult.bottom - 0.6), b = Offset(r.center.dx, r.bottom - radius - 1.9), a = r.top + 4.3, e = b.dy - radius - 1.2;
      zuege.add(r);
      buchsen.add(b);
      zahlen.add(Rect.fromCenter(center: Offset(r.center.dx, r.top + 2.1), width: 4.6, height: 2.9));
      schlitze.add((x: r.left + w * 0.68, oben: a + 0.6, unten: e - 0.8));
      felder.add((mitte: Offset(r.left + w * 0.27, (a + e) / 2), lang: e - a, dreh: -math.pi / 2));
    }
  }

  static const teil = 0.44;

  final Size g;
  final KopfhoererSpiel s;
  final bool hoch;
  late final Rect pult, geraet, nadelfeld, kopf;
  late final Offset knopf, park;
  late final double knopfradius, radius;

  /// Je Bild: alles, nur der Ausblick, und wo sein Schild hängt.
  final zellen = <Rect>[], orte = <Rect>[], daheim = <Schildlage>[];

  /// Je Regler: der ganze Streifen, die Zahl, der Schlitz, der Platz für das Schild, die Buchse.
  final zuege = <Rect>[], zahlen = <Rect>[], schlitze = <({double x, double oben, double unten})>[], felder = <Schildlage>[], buchsen = <Offset>[];

  Schildlage platz(Hoerbildplatz b) => b.kanal?.fest ?? false ? felder[b.kanal!.nr] : daheim[b.nr];
  Offset get stecker => s.steckt == null ? park : buchsen[s.steckt!.nr];
}

typedef Schildlage = ({Offset mitte, double lang, double dreh});

Schildlage mischeLage(Schildlage a, Schildlage b, double k) => (mitte: Offset.lerp(a.mitte, b.mitte, k)!, lang: a.lang + (b.lang - a.lang) * k, dreh: a.dreh + (b.dreh - a.dreh) * k);

class Hoermaler {
  Hoermaler(this.p, this.s, {required this.dichte}) {
    grund = rastere(p.g * dichte, (c) {
      c.scale(dichte);
      _tisch(c);
      _bretter(c);
      _pult(c);
      _instrument(c);
      _knopfgrund(c);
    });
    for (final (i, r) in p.orte.indexed) {
      final (o, u, q) = _mass(r);
      fest.add(
        rastere(r.size * dichte, (c) {
          c
            ..scale(dichte)
            ..clipRRect(RRect.fromRectAndRadius(Offset.zero & r.size, const Radius.circular(0.5)))
            ..translate(o.dx - r.left, o.dy - r.top)
            ..scale(u);
          hoerbilder[s.bilder[i].ort]!.fest(Stift(c, 31 + i), q);
        }),
      );
    }
  }

  final Hoerplan p;
  final KopfhoererSpiel s;
  final double dichte;
  late final ui.Image grund;
  final fest = <ui.Image>[];

  void dispose() {
    grund.dispose();
    for (final b in fest) {
      b.dispose();
    }
  }

  static (Offset, double, Rect) _mass(Rect r) {
    final u = math.min(r.width / 10.4, r.height / 11), o = Offset(r.center.dx, r.bottom - 1.1 * u);
    return (o, u, Rect.fromLTRB((r.left - o.dx) / u, (r.top - o.dy) / u, (r.right - o.dx) / u, (r.bottom - o.dy) / u));
  }

  static void bild(Canvas c, ui.Image i, Rect r) => c.drawImageRect(i, Rect.fromLTWH(0, 0, i.width.toDouble(), i.height.toDouble()), r, Paint()..filterQuality = FilterQuality.medium);

  void _tisch(Canvas c) {
    final r = Offset.zero & p.g, s = Stift(c, 12);
    c.drawRect(r, Paint()..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, const [Color(0xFF1C1512), Color(0xFF3A271B), Color(0xFF1C120C)], const [0, 0.55, 1]));
    for (var i = 0; i < 70; i++) {
      final y = s.z.zwischen(0, r.height), x = s.z.zwischen(-10, r.width);
      s.linie(
        Path()
          ..moveTo(x, y)
          ..quadraticBezierTo(x + 12, y + s.z.zwischen(-0.8, 0.8), x + s.z.zwischen(20, 40), y + s.z.zwischen(-0.5, 0.5)),
        i.isEven ? const Color(0x26000000) : const Color(0x12FFD9A8),
        s.z.zwischen(0.1, 0.35),
      );
    }
  }

  /// Jeder Ort hat einen Rahmen, und darunter eine Leiste für sein Schild.
  void _bretter(Canvas c) {
    final s = Stift(c, 13);
    for (final (i, r) in p.zellen.indexed) {
      s.koerper(_eck(r.left - 0.1, r.top - 0.1, r.right + 0.1, r.bottom + 0.1, 0.7), const Color(0xFF6A482F), h: 0.5, kante: 0.14);
      final d = p.daheim[i];
      s
        ..linie(_eck(d.mitte.dx - d.lang / 2, d.mitte.dy - 1.2, d.mitte.dx + d.lang / 2, d.mitte.dy + 1.2, 0.2), const Color(0x59180C06), 0.14)
        ..kreis(d.mitte, 0.24, const Color(0xFFB9A27A));
    }
  }

  void _pult(Canvas c) {
    final s = Stift(c, 14), r = p.pult, blech = _eck(r.left, r.top, r.right, r.bottom, 0.9);
    s
      ..koerper(blech, const Color(0xFF2C2F31), h: 0.8, glanz: 0.12)
      ..koernung(blech, 380, const Color(0x18FFFFFF), const Color(0x2E000000), r: 0.07);
    for (final (i, z) in p.zuege.indexed) {
      if (i > 0) s.strich(z.topLeft + const Offset(0, 0.8), z.bottomLeft - const Offset(0, 0.8), const Color(0x66000000), 0.16);
      final a = p.zahlen[i], f = p.felder[i], q = p.schlitze[i], b = p.buchsen[i];
      s.papier(_eck(a.left, a.top, a.right, a.bottom, 0.3), const Color(0xFFF1E6CC), h: 0.12, fasern: 10);
      maleText(c, this.s.kanaele[i].zahl, a.center, 2.2, const Color(0xFF2B2119), dick: FontWeight.w700);
      // Ein helles Viereck: Hier klebte einmal etwas.
      final h = Rect.fromCenter(center: f.mitte, width: 2.8, height: f.lang);
      s.c.drawRRect(RRect.fromRectAndRadius(h, const Radius.circular(0.2)), Paint()..color = const Color(0x33D8D2C2));
      s.linie(_eck(h.left, h.top, h.right, h.bottom, 0.2), const Color(0x26FFFFFF), 0.1);
      for (var k = 0; k < 5; k++) {
        s.kreis(Offset(s.z.zwischen(h.left + 0.3, h.right - 0.3), s.z.zwischen(h.top + 0.3, h.bottom - 0.3)), s.z.zwischen(0.1, 0.3), const Color(0x33C9A86A));
      }
      // Der Regler, ganz unten.
      final m = (q.unten - q.oben > 9 ? 0.6 : 0.42) * math.min(1, z.width / 10);
      for (var k = 0; k <= 8; k++) {
        final y = q.unten - (q.unten - q.oben) * k / 8;
        s
          ..strich(Offset(q.x - 1.5, y), Offset(q.x - (k % 4 == 0 ? 0.6 : 0.95), y), const Color(0x99E8E0CC), 0.12)
          ..strich(Offset(q.x + (k % 4 == 0 ? 0.6 : 0.95), y), Offset(q.x + 1.5, y), const Color(0x99E8E0CC), 0.12);
      }
      final schlitz = _eck(q.x - 0.4, q.oben - 0.5, q.x + 0.4, q.unten + 0.5, 0.4);
      c
        ..drawPath(schlitz.shift(const Offset(0.1, 0.13)), Paint()..color = const Color(0x40FFFFFF))
        ..drawPath(schlitz, Paint()..color = const Color(0xFF070808));
      Mischpult.griff(c, Offset(q.x, q.unten - 4.2 * m), m, matt: true);
      // Die Buchse: eine Mutter und ein Loch.
      s
        ..metall(vieleck([for (var k = 0; k < 6; k++) b + Offset.fromDirection(k * math.pi / 3 + 0.2 * i, p.radius * 1.12)]), const Color(0xFFB9BDC0), h: 0.25, kante: 0.1)
        ..metall(kreisPfad(b, p.radius * 0.8), const Color(0xFFC9A24A), h: 0, kante: 0.1)
        ..kreis(b, p.radius * 0.48, const Color(0xFF060606));
    }
    for (final e in [r.topLeft + const Offset(1, 1), r.topRight + const Offset(-1, 1), r.bottomLeft + const Offset(1, -1), r.bottomRight + const Offset(-1, -1)]) {
      maleSchraube(s, e, 0.45);
    }
  }

  Rect get _skala => p.nadelfeld.deflate(1);
  Offset get _drehpunkt => Offset(_skala.center.dx, _skala.bottom - 0.6);
  double get _nadel => _skala.height - 1.4;
  static double _w(double a) => -math.pi / 2 + (a.clamp(0.0, 1.35) / 1.35 - 0.5) * 1.9;

  void _instrument(Canvas c) {
    final s = Stift(c, 15), r = p.nadelfeld, f = RRect.fromRectAndRadius(_skala, const Radius.circular(0.6)), d = _drehpunkt, n = _nadel;
    s
      ..koerper(_eck(r.left, r.top, r.right, r.bottom, 1.1), const Color(0xFF17191A), h: 0.6, glanz: 0.3)
      ..metall(_eck(r.left + 0.6, r.top + 0.6, r.right - 0.6, r.bottom - 0.6, 0.8), const Color(0xFFC29A48), h: 0);
    c
      ..drawRRect(f, Paint()..shader = const RadialGradient(center: Alignment(0, 0.9), radius: 1.2, colors: [Color(0xFFFFF3CF), Color(0xFFF1D79A), Color(0xFFC79A55)], stops: [0, 0.6, 1]).createShader(f.outerRect))
      ..save()
      ..clipRRect(f);
    void bogen(double a, double b, Color x, double breit, double q) => c.drawArc(
      Rect.fromCircle(center: d, radius: q),
      _w(a),
      _w(b) - _w(a),
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = breit
        ..color = x,
    );
    bogen(0, 1.35, const Color(0x662B2119), 0.12, n * 0.86);
    bogen(1.05, 1.35, const Color(0xFFD9682B), 0.9, n * 0.93);
    for (var k = 0; k <= 9; k++) {
      final e = Offset.fromDirection(_w(k * 0.15));
      s.strich(d + e * n * 0.86, d + e * (n * (k % 3 == 0 ? 1.02 : 0.95)), const Color(0xFF2B2119), k % 3 == 0 ? 0.22 : 0.14);
    }
    c.restore();
  }

  void nadel(Canvas c, double a) {
    final d = _drehpunkt, e = Offset.fromDirection(_w(a)), r = _skala;
    c
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(r, const Radius.circular(0.6)))
      ..drawLine(
        d + const Offset(0.2, 0.3),
        d + e * _nadel + const Offset(0.2, 0.3),
        Paint()
          ..color = const Color(0x4D2B1A08)
          ..strokeWidth = 0.26,
      )
      ..drawLine(
        d,
        d + e * _nadel,
        Paint()
          ..color = const Color(0xFF1D1512)
          ..strokeWidth = 0.25
          ..strokeCap = StrokeCap.round,
      )
      ..drawCircle(d, 1, Paint()..color = const Color(0xFF1D1512))
      ..drawPath(vieleck([r.topLeft, Offset(r.left + r.width * 0.4, r.top), Offset(r.left + r.width * 0.16, r.bottom), r.bottomLeft]), Paint()..color = const Color(0x1FFFFFFF))
      ..restore();
  }

  static const _von = -math.pi * 1.25, _bis = math.pi * 0.25;

  void _knopfgrund(Canvas c) {
    final s = Stift(c, 16), o = p.knopf, r = p.knopfradius;
    for (var i = 0; i <= 10; i++) {
      final e = Offset.fromDirection(_von + (_bis - _von) * i / 10);
      s.kreis(o + e * (r + 0.75), 0.13 + 0.03 * i, Color.lerp(const Color(0xFFD8CFB8), const Color(0xFFE8883A), i / 10)!);
    }
    s
      ..schatten(kreisPfad(o, r), h: 0.8)
      ..metall(kreisPfad(o, r), const Color(0xFF9EA3A6), h: 0)
      ..koerper(kreisPfad(o, r * 0.84), const Color(0xFF26282A), h: 0, glanz: 0.35);
  }

  void knopf(Canvas c, double laut, {bool gefasst = false, double glueht = 0}) {
    final s = Stift(c, 17), o = p.knopf, r = p.knopfradius, w = _von + (_bis - _von) * laut, e = Offset.fromDirection(w);
    for (var i = 0; i < 18; i++) {
      final d = Offset.fromDirection(w + i * math.pi / 9);
      s.strich(o + d * r * 0.86, o + d * r * 0.98, const Color(0x73101214), 0.2);
    }
    s
      ..strich(o + e * r * 0.3, o + e * r * 0.76, const Color(0xFFFFD27A), 0.42)
      ..linie(kreisPfad(o, r * 0.6), const Color(0x22FFFFFF), 0.12);
    if (gefasst || glueht > 0) {
      s.linie(kreisPfad(o, r + 0.35), Color.fromRGBO(255, 220, 140, gefasst ? 0.9 : 0.9 * glueht), 0.35);
    }
  }

  void ort(Canvas c, int i, {double hell = 0}) {
    final r = p.orte[i], b = s.bilder[i], da = b.kanal?.fest ?? false;
    final (o, u, q) = _mass(r);
    bild(c, fest[i], r);
    c
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(r, const Radius.circular(0.5)))
      ..translate(o.dx, o.dy)
      ..scale(u);
    hoerbilder[b.ort]!.lebt(Hoerlage(c, q, b.ort, b.uhr));
    c.restore();
    if (hell > 0) {
      c.drawRRect(
        RRect.fromRectAndRadius(r.inflate(0.15), const Radius.circular(0.6)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.45
          ..color = Color.fromRGBO(255, 220, 140, hell),
      );
    }
    if (!da) return;
    // Das Schild klebt jetzt am Pult. Hier steht nur noch, an welchem Regler.
    final d = p.daheim[i].mitte, st = Stift(c, 3);
    st.papier(_eck(d.dx - 2.6, d.dy - 1.3, d.dx + 2.6, d.dy + 1.3, 0.3), const Color(0xFFF1E6CC), h: 0.12, fasern: 8);
    maleText(c, b.kanal!.zahl, d, 1.9, const Color(0xFF2B2119), dick: FontWeight.w700);
  }

  /// Ein Stück Kreppband mit Heddas Handschrift, oder mit einer anderen.
  static void schild(Canvas c, Schildlage l, String name, {double hebt = 0, double wackelt = 0, double glueht = 0}) {
    final b = l.lang, r = Rect.fromCenter(center: Offset.zero, width: b, height: 2.7), s = Stift(c, name.length);
    c
      ..save()
      ..translate(l.mitte.dx, l.mitte.dy - 0.5 * hebt)
      ..rotate(l.dreh + wackelt)
      ..scale(1 + 0.12 * hebt);
    final o = <Offset>[], zacken = 5;
    for (var i = 0; i <= zacken; i++) {
      o.add(Offset(r.left + (i.isOdd ? 0.28 : 0), r.top + r.height * i / zacken));
    }
    for (var i = zacken; i >= 0; i--) {
      o.add(Offset(r.right - (i.isOdd ? 0.28 : 0), r.top + r.height * i / zacken));
    }
    final p = vieleck(o);
    if (glueht > 0) c.drawPath(_eck(r.left - 0.5, r.top - 0.5, r.right + 0.5, r.bottom + 0.5, 0.5), Paint()..color = Color.fromRGBO(255, 214, 120, 0.75 * glueht));
    s.papier(p, const Color(0xFFF3E7C4), h: 0.15 + 0.7 * hebt, fasern: 26);
    final m = TextPainter(
      text: TextSpan(text: name, style: const TextStyle(fontFamily: MSchriftFamilie.papierHand, fontSize: 30, fontWeight: FontWeight.w700)),
      textDirection: TextDirection.ltr,
    )..layout();
    final h = math.min(2.5, (b - 1.2) / m.width * 30);
    m.dispose();
    maleText(c, name, Offset.zero, h, const Color(0xFF2E2230), schrift: MSchriftFamilie.papierHand, dick: FontWeight.w700, zeile: 1);
    c.restore();
  }

  /// Der Kopfhörer liegt auf dem Pult. Je lauter es ist, desto mehr zappelt er.
  void kopfhoerer(Canvas c, double t, double pegel) {
    final s = Stift(c, 18), r = p.kopf, k = r.height / 10, laut = pegel.clamp(0.0, 1.4), z = laut > 1.05 ? 0.35 : 0.1 * laut, o = r.center + Offset(z * math.sin(t * 61), z * math.sin(t * 47));
    for (final d in const [-1.0, 1.0]) {
      for (var i = 0; i < 3; i++) {
        final a = (laut * 1.3 - 0.3 * i).clamp(0.0, 1.0);
        if (a <= 0.02) continue;
        c.drawArc(
          Rect.fromCircle(center: o + Offset(d * (3.6 + 0.9 * i) * k, 1.6 * k), radius: 2.2 * k),
          d < 0 ? math.pi - 0.6 : -0.6,
          1.2,
          false,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.34 * k
            ..strokeCap = StrokeCap.round
            ..color = (laut > 1.05 ? const Color(0xFFFF9A50) : const Color(0xFFFFE2A0)).withValues(alpha: 0.9 * a),
        );
      }
    }
    final band = Path()
      ..moveTo(o.dx - 4 * k, o.dy + 0.6 * k)
      ..cubicTo(o.dx - 4.4 * k, o.dy - 6 * k, o.dx + 4.4 * k, o.dy - 6 * k, o.dx + 4 * k, o.dy + 0.6 * k);
    s
      ..strang(band, const Color(0xFF3A3230), 1.25 * k, h: 0.5)
      ..linie(band.shift(Offset(0, 0.36 * k)), const Color(0xFF8A5A3A), 0.4 * k);
    for (final d in const [-1.0, 1.0]) {
      final m = o + Offset(d * 3.9 * k, 1.7 * k);
      s
        ..koerper(_eck(m.dx - (d < 0 ? 1.1 : 1.5) * k, m.dy - 2.2 * k, m.dx + (d < 0 ? 1.5 : 1.1) * k, m.dy + 2.2 * k, 1.1 * k), const Color(0xFF7A4A34), h: 0.3, kante: 0.1)
        ..koerper(_eck(m.dx - (d < 0 ? 1.9 : 0.2) * k, m.dy - 1.8 * k, m.dx + (d < 0 ? 0.2 : 1.9) * k, m.dy + 1.8 * k, 0.8 * k), const Color(0xFF2A2C2E), h: 0, glanz: 0.35, kante: 0.1)
        ..kreis(m + Offset(d * 0.95 * k, 0), 0.4 * k, const Color(0xFFC29A48));
    }
  }

  /// Hier kommt das Kabel aus dem Kopfhörer.
  Offset get kabelanfang => p.kopf.center + Offset(-4.4, 3.7) * (p.kopf.height / 10);

  /// Das Kabel, und auf ihm wandert, was man gerade hört.
  void kabel(Canvas c, Offset stecker, double drin, double t, double pegel) {
    final a = kabelanfang, e = stecker + Offset(0, 3.4 * (1 - drin)), d = (e - a).distance, tief = 3 + 0.16 * d;
    final w = Path()
      ..moveTo(a.dx, a.dy)
      ..cubicTo(a.dx - 0.6, a.dy + tief, e.dx + (e.dx < a.dx ? 1.4 : -1.4), e.dy + tief * (0.9 - 0.3 * drin), e.dx, e.dy);
    Stift(c, 19).strang(w, const Color(0xFF26221F), 0.72, h: 0.5);
    if (pegel < 0.05) return;
    final m = w.computeMetrics().first;
    for (var i = 0; i < 6; i++) {
      final v = (1 - (t * 0.9 + i / 6) % 1) * m.length, q = m.getTangentForOffset(v);
      if (q != null) {
        c.drawCircle(q.position, 0.2 + 0.24 * pegel.clamp(0.0, 1.2), Paint()..color = Color.fromRGBO(255, 214, 130, (0.35 + 0.6 * pegel).clamp(0.0, 1.0)));
      }
    }
  }

  /// Der Stecker. [drin] eins heißt: Man sieht nur noch seine Kappe von vorn, und wie weit sie gedreht ist.
  void stecker(Canvas c, Offset o, double drin, double winkel, {bool gefasst = false, double glueht = 0, bool wackelt = false, double t = 0}) {
    final s = Stift(c, 20), r = p.radius * 0.86, frei = 1 - drin;
    if (gefasst || glueht > 0) {
      s.linie(eckPfad(o - Offset(0, 1.2 * frei), 2 * r + 1.6, 2 * r + 1.6 + 4.6 * frei, r + 0.8), Color.fromRGBO(255, 220, 140, gefasst ? 0.85 : 0.85 * glueht), 0.35);
    }
    if (frei > 0.05) {
      final h = 4.4 * frei;
      s
        ..metall(_eck(o.dx - 0.55, o.dy - 1.4 - h, o.dx + 0.55, o.dy - 1.2, 0.5), const Color(0xFFE0B64E), h: 0.3)
        ..strich(Offset(o.dx - 0.55, o.dy - 1.4 - h * 0.62), Offset(o.dx + 0.55, o.dy - 1.4 - h * 0.62), const Color(0xFF2A2220), 0.26)
        ..strich(Offset(o.dx - 0.55, o.dy - 1.4 - h * 0.34), Offset(o.dx + 0.55, o.dy - 1.4 - h * 0.34), const Color(0xFF2A2220), 0.26);
    }
    final b = 2.1 + (2 * r - 2.1) * drin, h = 4.6 + (2 * r - 4.6) * drin;
    s.koerper(eckPfad(o + Offset(0, 0.9 * frei), b, h, 0.6 + (r - 0.6) * drin), const Color(0xFF34302E), h: 0.35, glanz: 0.35, kante: 0.12);
    if (drin < 0.5) {
      for (var i = 0; i < 4; i++) {
        s.strich(Offset(o.dx - 0.8, o.dy + 0.2 + 0.7 * i), Offset(o.dx + 0.8, o.dy + 0.2 + 0.7 * i), const Color(0x59000000), 0.18);
      }
      return;
    }
    for (var i = 0; i < 12; i++) {
      final d = Offset.fromDirection(winkel - math.pi / 2 + i * math.pi / 6);
      s.strich(o + d * r * 0.68, o + d * r * 0.94, i == 0 ? const Color(0xFFFFD27A) : const Color(0x66000000), i == 0 ? 0.42 : 0.2);
    }
    if (!wackelt) return;
    // Es knistert, bis er richtig sitzt.
    for (var i = 0; i < 3; i++) {
      if (math.sin(t * 27 + i * 2.2) < 0.2) continue;
      final d = Offset.fromDirection(i * 2.1 + (t * 5).floor() * 1.3), n = Offset(-d.dy, d.dx);
      s.linie(
        Path()
          ..moveTo((o + d * (r + 0.3)).dx, (o + d * (r + 0.3)).dy)
          ..lineTo((o + d * (r + 0.9) + n * 0.4).dx, (o + d * (r + 0.9) + n * 0.4).dy)
          ..lineTo((o + d * (r + 1.2) - n * 0.3).dx, (o + d * (r + 1.2) - n * 0.3).dy)
          ..lineTo((o + d * (r + 1.9)).dx, (o + d * (r + 1.9)).dy),
        const Color(0xFFBFE4FF),
        0.22,
      );
    }
  }

  /// Rechts herum: So sitzt er wieder.
  void pfeil(Canvas c, Offset m, double r, double t, double staerke) {
    final von = -math.pi * 0.7 + (t * 1.4) % (math.pi * 2), f = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5
      ..strokeCap = StrokeCap.round
      ..color = Color.fromRGBO(255, 220, 140, 0.95 * staerke);
    c.drawArc(Rect.fromCircle(center: m, radius: r), von - 1.7, 1.7, false, f);
    final e = m + Offset.fromDirection(von, r), d = Offset.fromDirection(von + math.pi / 2);
    c.drawPath(vieleck([e + d * 1.2, e + Offset.fromDirection(von) * 0.85 - d * 0.2, e - Offset.fromDirection(von) * 0.85 - d * 0.2]), Paint()..color = f.color);
  }
}

Path _eck(double l, double o, double r, double u, [double rund = 0]) => Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTRB(l, o, r, u), Radius.circular(rund)));
