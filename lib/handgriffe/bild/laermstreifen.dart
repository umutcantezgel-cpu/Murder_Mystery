import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../stil/stil.dart';
import '../laermstreifen_spiel.dart';
import 'fundstuecke.dart';
import 'geraet.dart';
import 'stift.dart';

/// Wo der alte Streifen läuft, wo das Messgerät steht und wo die Dinge liegen, die klingen.
class Laermplan {
  Laermplan(Rect frei, this.g, LaermSpiel s) : hoch = g.height > g.width * 0.9 {
    final n = s.laute.length;
    if (hoch) {
      final oben = frei.top + 0.6;
      m = math.min(g.width / 55, (g.height * 0.805 - oben) / 80);
      streifen = Rect.fromLTWH(0, oben, g.width, 21 * m);
      kasten = Rect.fromLTWH(1.4, streifen.bottom + 10.2 * m, g.width * 0.585, 18 * m);
      final x = (kasten.right + g.width) / 2;
      stempel = Offset(x - 4.9 * m, kasten.top + 6.6 * m);
      rotstift = Offset(x + 4.9 * m, kasten.top + 6.6 * m);
      final spalten = n <= 4 ? 2 : 3, zeilen = (n / spalten).ceil(), feld = Rect.fromLTRB(1, kasten.bottom + 1.6 * m, g.width - 1, math.max(g.height * 0.805, kasten.bottom + 28 * m));
      _verteile(feld, n, spalten, zeilen);
    } else {
      m = math.min(g.width / 122, g.height / 57);
      final oben = math.max(10.6, math.min(frei.top, 11.4));
      streifen = Rect.fromLTWH(0, oben, g.width, 16.4 * m);
      kasten = Rect.fromLTWH(2.4, streifen.bottom + 1.6 * m, 33 * m, 15.4 * m);
      stempel = Offset(g.width / 2 + 21.5 * m, streifen.bottom + 5.4 * m);
      rotstift = Offset(g.width / 2 + 32.5 * m, streifen.bottom + 5.4 * m);
      _verteile(Rect.fromLTRB(g.width * teil + 1, streifen.bottom + 11 * m, g.width - 10, math.min(g.height - 1.4, streifen.bottom + 29 * m)), n, n, 1);
    }
    mitte = Offset(g.width / 2, streifen.center.dy);
    fenster = Rect.fromLTRB(kasten.left + 15.2 * m, kasten.top + 2.6 * m, kasten.right - 2.4 * m, kasten.bottom - 2.6 * m);
    trichter = Offset(kasten.left + 7.8 * m, kasten.center.dy);
    schild = Rect.fromCenter(center: Offset(mitte.dx, streifen.bottom + (hoch ? 5.4 : 4.6) * m), width: (hoch ? 33 : 30) * m, height: (hoch ? 8.4 : 7) * m);
    zettel = Rect.fromCenter(center: mitte, width: LaermSpiel.zettelBreit * minute, height: streifen.height + 1.8 * m);
  }

  void _verteile(Rect r, int n, int spalten, int zeilen) {
    final h = r.height / zeilen;
    for (var i = 0; i < n; i++) {
      final z = i ~/ spalten, inZeile = math.min(spalten, n - z * spalten), b = r.width / math.max(inZeile, hoch ? 2 : 1);
      final links = r.left + (r.width - b * inZeile) / 2;
      felder.add(Rect.fromLTWH(links + (i % spalten) * b, r.top + z * h, b, h));
    }
    gross = math.min(felder.map((f) => f.width).reduce(math.min) * 0.8, (h - 3.6 * m) * 0.98);
  }

  final Size g;
  final bool hoch;
  late final double m, gross;
  late final Rect streifen, kasten, fenster, schild, zettel;
  late final Offset mitte, stempel, rotstift, trichter;
  final felder = <Rect>[];

  /// So viel der Breite bekommen im Querformat die Meldungen.
  static const teil = 0.35;

  /// So breit ist eine Minute.
  double get minute => 13 * m;
  double get hub => streifen.height * 0.36;
  double x(double t, double rolle, [double zoom = 1]) => mitte.dx + (t - rolle) * minute * zoom;

  /// Dort steht das Ding, wenn es keiner anfasst.
  Offset ding(int i) => felder[i].center - Offset(0, 1.7 * m);
}

/// Zeichnet den Streifen, den Zettel, das Messgerät und die Werkzeuge.
class Laermmaler {
  Laermmaler(this.p, this.s, {required this.dichte, required this.uhr, required this.da, required this.fehlt}) {
    grund = rastere(p.g * dichte, (c) {
      c.scale(dichte);
      _tisch(c);
      _kasten(c);
    });
    for (final l in s.laute) {
      final r = p.gross * 0.62;
      dinge.add(
        rastere(Size.square(r * 2 * dichte), (c) {
          c
            ..scale(dichte)
            ..translate(r, r);
          _ding(c, l);
        }),
      );
    }
  }

  final Laermplan p;
  final LaermSpiel s;
  final double dichte;

  /// Die volle Stunde, bei der die Minuten von vorn zählen.
  final int uhr;
  final String da, fehlt;
  late final ui.Image grund;
  final dinge = <ui.Image>[];

  void dispose() {
    grund.dispose();
    for (final b in dinge) {
      b.dispose();
    }
  }

  static const tinte = Color(0xFF2C3A78), gruen = Color(0xFF1E8A5C), rot = Color(0xFFC63A2E), _papier = Color(0xFFF3EAD3), _raster = Color(0xFFC98A58);
  static final _bild = Paint()..filterQuality = FilterQuality.medium;

  static Paint _z(Color f, double b) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = b
    ..color = f;

  /// So breit ist das Schildchen von [l].
  double _breite(Laut l) => math.min(p.felder[l.nr].width - 1, 3 * p.m + l.name.length * 1.34 * p.m);

  void _tisch(Canvas c) {
    final r = Offset.zero & p.g, st = Stift(c, 61), m = p.m, z = math.Random(4);
    maleHolz(st, Path()..addRect(r.inflate(1)), const Color(0xFF6E4A2E), h: 0);
    for (var y = r.top + 17.0; y < r.bottom; y += 19) {
      st
        ..strich(Offset(0, y), Offset(r.right, y + 0.2), const Color(0x66160C06), 0.3)
        ..strich(Offset(0, y + 0.3), Offset(r.right, y + 0.5), const Color(0x22FFE2B8), 0.16);
    }
    c.drawRect(r, Paint()..shader = ui.Gradient.radial(Offset(p.g.width * 0.42, p.streifen.bottom + 6), p.g.longestSide * 0.72, const [Color(0x3DFFD79A), Color(0x00000000), Color(0x99080504)], const [0, 0.5, 1]));
    // Ein Tintenklecks und ein Rand von einer Tasse, den keiner zugibt.
    st
      ..linie(ovalPfad(Offset(p.g.width * 0.8, p.g.height * 0.93), 12 * m, 11.6 * m), const Color(0x2E2A1408), 0.7 * m)
      ..kreis(Offset(p.g.width * 0.16, p.g.height * 0.94), 0.8 * m, const Color(0x552C3A78))
      ..kreis(Offset(p.g.width * 0.18, p.g.height * 0.95), 0.3 * m, const Color(0x552C3A78));
    // Das Brett, über das der Streifen läuft.
    final b = p.streifen.inflate(1.5 * m);
    maleBlech(st, Path()..addRect(Rect.fromLTRB(-2, b.top, p.g.width + 2, b.bottom)), const Color(0xFF59625F), h: 0.9 * m);
    for (var x = 3 * m; x < p.g.width; x += 13 * m) {
      final o = z.nextDouble() * 0.2;
      maleSchraube(st, Offset(x, b.top + 0.75 * m + o * 0), 0.45 * m);
      maleSchraube(st, Offset(x, b.bottom - 0.75 * m), 0.45 * m);
    }
    // Zettelchen, auf denen steht, was da liegt.
    for (final l in s.laute) {
      final f = p.felder[l.nr], o = Offset(f.center.dx, f.bottom - 1.9 * m), w = (z.nextDouble() - 0.5) * 0.05;
      final breite = _breite(l);
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..rotate(w);
      st.papier(eckPfad(Offset.zero, breite, 3.3 * m, 0.2), const Color(0xFFF2E7CB), h: 0.3, fasern: 14);
      _schrift(c, l.name, Offset.zero, 2.5 * m, const Color(0xFF3A2E22), breite - 0.8 * m, 3 * m);
      c.restore();
    }
    for (final (o, t, f) in [(p.stempel, da, gruen), (p.rotstift, fehlt, rot)]) {
      final q = o + Offset(0, p.hoch ? 8 * m : 5.9 * m);
      st.papier(eckPfad(q, 9 * m, 3.3 * m, 0.2), const Color(0xFFF2E7CB), h: 0.3, fasern: 14);
      _schrift(c, t, q, 2.6 * m, f, 8.4 * m, 3 * m);
    }
  }

  /// Handschrift, so groß wie möglich in [breit] mal [hoch].
  static void _schrift(Canvas c, String t, Offset o, double gross, Color f, double breit, double hoch, {String schrift = MSchriftFamilie.papierHand}) {
    var g = gross;
    TextPainter satz() => TextPainter(
      text: TextSpan(text: t, style: TextStyle(fontFamily: schrift, fontSize: 30, height: 1.02, fontWeight: FontWeight.w700, color: f)),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    )..layout(maxWidth: breit / g * 30);
    var p = satz();
    while ((p.height * g / 30 > hoch || p.maxIntrinsicWidth * g / 30 > breit * (hoch / g).floor().clamp(1, 9)) && g > gross * 0.4) {
      g *= 0.94;
      p.dispose();
      p = satz();
    }
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(g / 30);
    p.paint(c, Offset(-p.width / 2, -p.height / 2));
    c.restore();
    p.dispose();
  }

  void _kasten(Canvas c) {
    final st = Stift(c, 62), m = p.m, k = p.kasten, f = p.fenster;
    final form = eckPfad(k.center, k.width, k.height, 1.8 * m);
    st.koerper(form, const Color(0xFF7E8C86), h: 1.6 * m, glanz: 0.3, tief: 0.34, kante: 0.3 * m);
    c
      ..save()
      ..clipPath(form);
    // Hammerschlaglack.
    for (var i = 0; i < 260; i++) {
      final o = Offset(st.z.zwischen(k.left, k.right), st.z.zwischen(k.top, k.bottom));
      st.hauch(o, st.z.zwischen(0.4, 1) * m, i.isEven ? const Color(0x1AFFFFFF) : const Color(0x1A000000));
    }
    c.restore();
    st.linie(eckPfad(k.center, k.width - 1.4 * m, k.height - 1.4 * m, 1.3 * m), const Color(0x44FFFFFF), 0.18 * m);
    for (final o in [k.topLeft + Offset(1.7, 1.7) * m, k.topRight + Offset(-1.7, 1.7) * m, k.bottomLeft + Offset(1.7, -1.7) * m, k.bottomRight + Offset(-1.7, -1.7) * m]) {
      maleSchraube(st, o, 0.55 * m);
    }
    // Das Ohr: ein Sieb aus Messing.
    final t = p.trichter, r = 5.6 * m;
    st
      ..metall(kreisPfad(t, r + 0.8 * m), messing, h: 0.5 * m)
      ..kreis(t, r, const Color(0xFF1D1A17));
    for (var ring = 0; ring < 5; ring++) {
      final n = ring == 0 ? 1 : ring * 6;
      for (var i = 0; i < n; i++) {
        final o = t + Offset.fromDirection(i / n * 2 * math.pi + ring * 0.2, ring * 1.18 * m);
        st
          ..kreis(o, 0.5 * m, const Color(0xFF8C6A2C))
          ..kreis(o + Offset(0.1, 0.12) * m, 0.38 * m, const Color(0xFF0B0908));
      }
    }
    c.drawCircle(t, r, Paint()..shader = ui.Gradient.linear(t - Offset(r, r), t + Offset(r, r), const [Color(0x55FFE8B8), Color(0x00FFFFFF), Color(0x55000000)], const [0, 0.5, 1]));
    // Das Fenster, hinter dem die Feder schreibt.
    st
      ..metall(eckPfad(f.center, f.width + 1.6 * m, f.height + 1.6 * m, 0.8 * m), const Color(0xFFB9BDBB), h: 0.4 * m)
      ..kreis(k.centerRight - Offset(1.3 * m, 0), 0.001, const Color(0x00000000));
    c.drawRect(f, Paint()..color = const Color(0xFFE9E4D6));
  }

  void _ding(Canvas c, Laut l) {
    final g = p.gross;
    if (l.bild == 'kragen') return _kragen(c, g / 12);
    if (l.geste == Lautgeste.ruehren) return _topf(c, g * 0.45, tee: l.bild == 'teetasse');
    final f = fundstuecke[l.bild] ?? fundstuecke['glocke']!, lang = l.bild == 'bleistift' || f.breite > f.hoehe * 2.6;
    final (b, h) = lang ? (f.breite * 0.8, f.breite * 0.8) : (f.breite, f.hoehe);
    final k = math.min(g * 1.02 / b, g * 0.96 / h);
    c
      ..scale(math.min(k, g / 6))
      ..rotate(lang ? -0.7 : 0);
    maleFundstueck(c, l.bild, 11 + l.nr);
  }

  /// Ein offener Hemdkragen: Hier sitzt das Räuspern.
  static void _kragen(Canvas c, double k) {
    c.scale(k);
    final st = Stift(c, 69);
    const haut = Color(0xFFD9A67C), hemd = Color(0xFFE9EEF0);
    st.koerper(
      Path()
        ..moveTo(-5.8, 5.6)
        ..lineTo(-5.6, 1.4)
        ..quadraticBezierTo(-4.6, -1.2, -2.6, -1.6)
        ..lineTo(2.6, -1.6)
        ..quadraticBezierTo(4.6, -1.2, 5.6, 1.4)
        ..lineTo(5.8, 5.6)
        ..close(),
      hemd,
      h: 0.6,
      tief: 0.16,
    );
    st.koerper(
      Path()
        ..moveTo(-2.5, -5.6)
        ..quadraticBezierTo(-2.2, -2.6, -2.9, -1)
        ..lineTo(0, 3.6)
        ..lineTo(2.9, -1)
        ..quadraticBezierTo(2.2, -2.6, 2.5, -5.6)
        ..quadraticBezierTo(0, -4.6, -2.5, -5.6)
        ..close(),
      haut,
      h: 0,
      tief: 0.3,
      kante: 0.1,
    );
    st
      ..hauch(const Offset(0, -4.9), 2.6, const Color(0x55703A1C))
      ..hauch(const Offset(0.25, -1.7), 0.9, const Color(0x55703A1C))
      ..hauch(const Offset(-0.15, -2), 0.7, const Color(0x55FFF0DC))
      ..linie(Path()..moveTo(-1.7, 0.2)..quadraticBezierTo(-0.7, 0.3, -0.25, 1.1), const Color(0x66703A1C), 0.16)
      ..linie(Path()..moveTo(1.7, 0.2)..quadraticBezierTo(0.7, 0.3, 0.25, 1.1), const Color(0x66703A1C), 0.16);
    for (final v in const [-1.0, 1.0]) {
      st.koerper(vieleck([Offset(v * 2.7, -2.5), Offset(v * 4.4, -1.3), Offset(v * 3, 3.3), Offset(v * 0.1, 3.5), Offset(v * 2.2, -0.5)]), const Color(0xFFF7FAFB), h: 0.35, tief: 0.12);
    }
    st
      ..strich(const Offset(0, 3.6), const Offset(0, 5.5), const Color(0x55405060), 0.12)
      ..koerper(kreisPfad(const Offset(0, 4.7), 0.4), const Color(0xFFD9DEE0), h: 0.1, kante: 0.08);
    for (var x = -5; x <= 5; x += 2) {
      if (x.abs() > 1) st.strich(Offset(x * 1.0, x.abs() > 3 ? 1.6 : 3.8), Offset(x * 1.02, 5.5), const Color(0x4D5C86A8), 0.16);
    }
  }

  void _topf(Canvas c, double r, {required bool tee}) {
    final st = Stift(c, 63);
    if (tee) {
      st
        ..koerper(kreisPfad(Offset.zero, r * 1.12), const Color(0xFFEFEAE0), h: r * 0.14, glanz: 0.3)
        ..linie(kreisPfad(Offset.zero, r * 1.02), const Color(0xFF6A8FB0), r * 0.03)
        ..koerper(eckPfad(Offset(r * 0.88, r * 0.1), r * 0.5, r * 0.2, r * 0.1), const Color(0xFFF4EFE6), h: r * 0.1)
        ..koerper(kreisPfad(Offset.zero, r * 0.74), const Color(0xFFF6F2EA), h: r * 0.12, glanz: 0.35);
      c.drawCircle(Offset.zero, r * 0.64, Paint()..shader = ui.Gradient.radial(Offset(-r * 0.15, -r * 0.2), r * 0.8, const [Color(0xFFC9823A), Color(0xFF7E4316)]));
      return;
    }
    for (final v in const [-1.0, 1.0]) {
      st.koerper(eckPfad(Offset(v * r * 1.08, 0), r * 0.36, r * 0.5, r * 0.12), const Color(0xFF2F4E7A), h: r * 0.12);
    }
    st
      ..koerper(kreisPfad(Offset.zero, r), const Color(0xFF3F6496), h: r * 0.22, glanz: 0.3, tief: 0.3)
      ..koerper(kreisPfad(Offset.zero, r * 0.91), const Color(0xFFEDE8DC), h: 0, glanz: 0.1, tief: 0.3);
    c.drawCircle(Offset.zero, r * 0.8, Paint()..shader = ui.Gradient.radial(Offset(-r * 0.2, -r * 0.25), r, const [Color(0xFFF0B04A), Color(0xFFD9822B), Color(0xFF9C4E16)], const [0, 0.6, 1]));
    for (var i = 0; i < 16; i++) {
      final o = Offset.fromDirection(st.z.zwischen(0, 6.3), r * st.z.zwischen(0.1, 0.7));
      i % 3 == 0 ? st.koerper(st.klecks(o, r * 0.09, r * 0.05), const Color(0xFF5E8A3A), h: 0, kante: 0) : st.linie(kreisPfad(o, r * st.z.zwischen(0.03, 0.07)), const Color(0x99FFE7A8), r * 0.018);
    }
  }

  /// Der Löffel im Topf, er zeigt nach [w].
  void loeffel(Canvas c, Laut l, Offset o, double w, double t) {
    final st = Stift(c, 64), r = p.gross * 0.45, tee = l.bild == 'teetasse', innen = r * (tee ? 0.34 : 0.46), spitze = o + Offset.fromDirection(w, innen), ende = spitze + Offset.fromDirection(w - 0.12, r * (tee ? 0.9 : 1.1));
    for (var i = 0; i < 2; i++) {
      c.drawArc(Rect.fromCircle(center: o, radius: innen + (i - 0.5) * r * 0.2), w - 1.5 - i * 0.4, 1.3, false, _z(const Color(0x66FFF0C8), r * 0.05));
    }
    final f = tee ? const Color(0xFFC4C8CC) : const Color(0xFFA9713D);
    st
      ..strang(
        Path()
          ..moveTo(spitze.dx, spitze.dy)
          ..lineTo(ende.dx, ende.dy),
        f,
        r * 0.13,
        h: r * 0.14,
      )
      ..koerper(gedreht(ovalPfad(Offset.zero, r * 0.36, r * 0.24), w, spitze), f, h: 0, kante: 0.1);
  }

  void ding(Canvas c, Laut l, Offset o, {double w = 0, double k = 1, double hoch = 0}) {
    final b = dinge[l.nr], r = p.gross * 0.62 * k;
    if (hoch > 0) c.drawOval(Rect.fromCenter(center: Offset(o.dx, p.ding(l.nr).dy + p.gross * 0.3), width: p.gross * 0.7, height: p.gross * 0.2), Paint()..color = Color.fromRGBO(0, 0, 0, 0.4 / (1 + hoch * 0.12)));
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(w)
      ..drawImageRect(b, Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble()), Rect.fromCircle(center: Offset.zero, radius: r), _bild)
      ..restore();
  }

  /// Ein Haken oder ein roter Ring am Schildchen von allem, was schon verglichen ist.
  void erledigt(Canvas c, Laut l) {
    final f = p.felder[l.nr], m = p.m, o = Offset(f.center.dx + math.min(f.width / 2 - 1.8 * m, _breite(l) / 2 + 0.6 * m), f.bottom - 3.1 * m);
    l.da ? _haken(c, o, 2 * m) : c.drawOval(Rect.fromCenter(center: o, width: 4 * m, height: 3 * m), _z(rot, 0.6 * m));
  }

  static void _haken(Canvas c, Offset o, double r) {
    c
      ..drawCircle(o, r, Paint()..color = gruen)
      ..drawCircle(o, r * 0.8, _z(const Color(0xAAFFFFFF), r * 0.1))
      ..drawPath(
        Path()
          ..moveTo(o.dx - r * 0.42, o.dy + r * 0.02)
          ..lineTo(o.dx - r * 0.1, o.dy + r * 0.36)
          ..lineTo(o.dx + r * 0.46, o.dy - r * 0.36),
        _z(const Color(0xFFFFFFFF), r * 0.24),
      );
  }

  /// Schallwellen vom Ding [o] zum Ohr des Geräts.
  void wellen(Canvas c, Offset o, double t) {
    final d = p.trichter - o, w = d.direction;
    for (var i = 0; i < 4; i++) {
      final q = (t * 1.3 + i / 4) % 1;
      c.drawArc(Rect.fromCircle(center: o, radius: p.gross * 0.4 + q * d.distance * 0.7), w - 0.42 + q * 0.2, 0.84 - q * 0.4, false, _z(Color.fromRGBO(255, 224, 160, 0.75 * math.sin(math.pi * q)), 0.5 * p.m));
    }
  }

  // Der alte Streifen.

  String _uhrzeit(int minute) {
    final alle = uhr * 60 + minute, h = (alle ~/ 60) % 24;
    return '$h:${(alle % 60).toString().padLeft(2, '0')}';
  }

  static final _worte = <(String, double, Color), TextPainter>{};
  static void _druck(Canvas c, String t, Offset o, double gross, Color f, {String schrift = MSchriftFamilie.papierMaschine}) {
    final q = _worte[(t, gross, f)] ??= TextPainter(
      text: TextSpan(text: t, style: TextStyle(fontFamily: schrift, fontSize: gross, height: 1, fontWeight: FontWeight.w700, color: f)),
      textDirection: TextDirection.ltr,
    )..layout();
    q.paint(c, o - Offset(q.width / 2, q.height / 2));
  }

  /// [zoom] unter 1 zeigt mehr Minuten auf einmal.
  void streifen(Canvas c, double zoom, {double glatt = 0}) {
    final r = p.streifen, m = p.m, y0 = p.mitte.dy, je = p.minute * zoom;
    double x(double t) => p.x(t, s.rolle, zoom);
    double zeit(double x) => s.rolle + (x - p.mitte.dx) / je;
    final a = math.max(s.von, zeit(0)), b = math.min(s.bis, zeit(p.g.width));
    final blatt = Rect.fromLTRB(math.max(-1, x(s.von)), r.top, math.min(p.g.width + 1, x(s.bis)), r.bottom);
    c
      ..drawRect(blatt.shift(Offset(0.3 * m, 0.5 * m)), Paint()..color = const Color(0x66000000))
      ..drawRect(blatt, Paint()..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, const [Color(0xFFFBF4E2), _papier, Color(0xFFDDD0B2)], const [0, 0.5, 1]))
      ..save()
      ..clipRect(blatt);
    final duenn = Paint()..color = _raster.withValues(alpha: 0.24)..strokeWidth = 0.13 * m, mittel = Paint()..color = _raster.withValues(alpha: 0.62)..strokeWidth = 0.22 * m, dick = Paint()..color = _raster..strokeWidth = 0.42 * m;
    final o = r.top + 2.6 * m, u = r.bottom - 4 * m;
    for (var i = 0; i <= 6; i++) {
      final y = o + (u - o) * i / 6;
      c.drawLine(Offset(blatt.left, y), Offset(blatt.right, y), i == 0 || i == 6 ? mittel : duenn);
    }
    if (zoom > 0.6) {
      for (var q = (a * 4).ceil(); q <= (b * 4).floor(); q++) {
        if (q % 4 != 0) c.drawLine(Offset(x(q / 4), o), Offset(x(q / 4), u), duenn);
      }
    }
    for (var q = a.ceil(); q <= b.floor(); q++) {
      c.drawLine(Offset(x(q * 1.0), o - (q % 5 == 0 ? 0.9 * m : 0)), Offset(x(q * 1.0), u + (q % 5 == 0 ? 0.6 : 0.9) * m), q % 5 == 0 ? dick : mittel);
      if (q % 5 == 0) _druck(c, _uhrzeit(q), Offset(x(q * 1.0), r.bottom - 1.9 * m), 2.7 * m, const Color(0xFF9A5F34));
    }
    final loch = Paint()..color = const Color(0xFF4A524F);
    for (var q = (a * 2).ceil(); q <= (b * 2).floor(); q++) {
      if (zoom < 0.6 && q.isOdd) continue;
      c.drawCircle(Offset(x(q / 2 + 0.25), r.top + 1.2 * m), 0.48 * m, loch);
      if (q % 10 != 0 && q % 10 != 9 || zoom > 0.6 && (q / 2 + 0.25 - (q / 10).round() * 5).abs() > 0.3) c.drawCircle(Offset(x(q / 2 + 0.25), r.bottom - 1.2 * m), 0.48 * m, loch);
    }
    // Was der Rotstift am Ende schraffiert.
    if (glatt > 0 && s.taubVon != null) {
      final l = x(s.taubVon!), e = l + (x(s.taubBis!) - l) * glatt;
      c
        ..save()
        ..clipRect(Rect.fromLTRB(l, o, e, u))
        ..drawRect(Rect.fromLTRB(l, o, e, u), Paint()..color = const Color(0x1FC63A2E));
      for (var q = l - 20 * m; q < e; q += 2.4 * m) {
        c.drawLine(Offset(q, u), Offset(q + (u - o) * 0.6, o), _z(const Color(0x59C63A2E), 0.34 * m));
      }
      c.restore();
    }
    // Die alte Linie.
    final linie = Path();
    final schritt = zoom > 0.6 ? 1 / 200 : 1 / 90;
    var erster = true;
    for (var t = a; t <= b; t += schritt) {
      final y = y0 - 0.7 * m - s.wert(t) * p.hub;
      erster ? linie.moveTo(x(t), y) : linie.lineTo(x(t), y);
      erster = false;
    }
    c.drawPath(linie, _z(tinte, 0.42 * m));
    _marken(c, x, zoom);
    c.restore();
    // Links und rechts biegt sich das Papier um die Walzen.
    c.drawRect(r, Paint()..shader = ui.Gradient.linear(r.centerLeft, r.centerRight, const [Color(0xCC17110B), Color(0x3317110B), Color(0x0017110B), Color(0x0017110B), Color(0x3317110B), Color(0xCC17110B)], const [0, 0.035, 0.09, 0.91, 0.965, 1]));
  }

  void _marken(Canvas c, double Function(double) x, double zoom) {
    final m = p.m, r = p.streifen, y = p.mitte.dy - 0.7 * m;
    for (final l in s.laute) {
      if (!l.erledigt) continue;
      final frisch = l == s.zuletzt && s.laeuft ? s.seitZeug : 9.0, o = Offset(x(l.ende > l.minute && l == s.zuletzt && frisch < 9 ? s.rolle : (l.minute + l.ende) / 2), y);
      if (l.da) {
        if (frisch > 0.3) _haken(c, Offset(o.dx, r.top + 4.9 * m), (frisch < 0.45 ? 2.6 : 2.1) * m * (zoom < 0.6 ? 0.8 : 1));
      } else {
        ring(c, o, ((frisch - 0.16) / 0.5).clamp(0, 1), zoom);
      }
    }
    if (s.taubGefunden) {
      final k = ((s.seitZeug - 0.16) / 0.4).clamp(0.0, 1.0), oben = r.top + 2 * m, unten = r.bottom - 3.4 * m;
      if (k > 0) c.drawLine(Offset(x(s.taubVon!), oben), Offset(x(s.taubVon!) + 0.3 * m * k, oben + (unten - oben) * k), _z(rot, 0.8 * m));
    }
  }

  /// Ein Kringel mit dem Rotstift um eine Stelle, an der nichts ist.
  void ring(Canvas c, Offset o, double k, double zoom) {
    if (k <= 0) return;
    final m = p.m, b = p.minute * 0.46 * math.max(zoom, 0.72), h = 4.6 * m, w = Path();
    for (var i = 0; i <= 46 * k; i++) {
      final a = -2.2 + i / 46 * 6.9, f = 1 + 0.05 * math.sin(i * 0.5) + i * 0.0016, q = o + Offset(math.cos(a) * b * f, math.sin(a) * h * f);
      i == 0 ? w.moveTo(q.dx, q.dy) : w.lineTo(q.dx, q.dy);
    }
    c
      ..drawPath(w, _z(rot.withValues(alpha: 0.9), 0.62 * m))
      ..drawPath(w.shift(Offset(0.12 * m, 0.1 * m)), _z(rot.withValues(alpha: 0.35), 0.9 * m));
  }

  // Der Zettel.

  void zettel(Canvas c, Laut l, Offset von) {
    final m = p.m, k = Curves.easeOutCubic.transform((s.seitZettel / 0.55).clamp(0, 1)), wackel = s.laeuft && s.falsch ? math.sin(s.seitZeug * 34) * 0.7 * m * math.exp(-s.seitZeug * 4) : 0.0;
    final o = Offset.lerp(von, p.mitte, k)! + Offset(wackel, -math.sin(k * math.pi) * 5 * m), g = 0.5 + 0.5 * k, r = Rect.fromCenter(center: Offset.zero, width: p.zettel.width, height: p.zettel.height);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(g)
      ..rotate((1 - k) * -0.4);
    final form = eckPfad(Offset.zero, r.width, r.height, 0.5 * m);
    c
      ..drawPath(form.shift(Offset(0.5 * m, 0.8 * m)), Paint()..color = const Color(0x33000000)..maskFilter = MaskFilter.blur(BlurStyle.normal, 0.5 * m))
      ..drawPath(form, Paint()..shader = ui.Gradient.linear(r.topLeft, r.bottomRight, const [Color(0x99F6FFFA), Color(0x66E8FBF2), Color(0x80DDF3EA)], const [0, 0.5, 1]))
      ..drawPath(form, _z(const Color(0xCC5E9C84), 0.24 * m));
    final linie = Path();
    const n = 260;
    for (var i = 0; i <= n; i++) {
      final d = (i / n - 0.5) * LaermSpiel.zettelBreit, q = Offset(d * p.minute, -0.7 * m - _zettelwert(l, d) * p.hub);
      i == 0 ? linie.moveTo(q.dx, q.dy) : linie.lineTo(q.dx, q.dy);
    }
    c
      ..drawPath(linie, _z(const Color(0x66FFFFFF), 1.1 * m))
      ..drawPath(linie, _z(gruen, 0.5 * m));
    // Oben und unten zeigt ein Pfeil auf die Minute.
    for (final v in const [-1.0, 1.0]) {
      c.drawPath(vieleck([Offset(-1.1 * m, v * r.height / 2), Offset(1.1 * m, v * r.height / 2), Offset(0, v * (r.height / 2 - 1.7 * m))]), Paint()..color = gruen);
    }
    c.restore();
    if (k < 1) return;
    schild(c, l.zettel, math.min(1, (s.seitZettel - 0.55) / 0.2), Offset(wackel, 0));
  }

  double _zettelwert(Laut l, double d) => l.ende > l.minute ? l.wert((d + 0.5) % 1) : l.wert(d + 0.5);

  void schild(Canvas c, String text, double k, Offset d) {
    if (k <= 0) return;
    final m = p.m, r = p.schild.shift(d), st = Stift(c, 65);
    c
      ..save()
      ..translate(r.center.dx, r.top)
      ..scale(1, k)
      ..rotate(-0.012)
      ..translate(-r.center.dx, -r.top);
    st
      ..papier(eckPfad(r.center, r.width, r.height, 0.5 * m), const Color(0xFFF8F0DA), h: 0.7 * m, fasern: 24)
      ..koerper(eckPfad(Offset(r.center.dx, r.top + 0.1 * m), 7 * m, 1.7 * m, 0.1), const Color(0xAAD9C48A), h: 0.1, kante: 0);
    _schrift(c, text, r.center.translate(0, 0.4 * m), 3.1 * m, const Color(0xFF33291F), r.width - 2.4 * m, r.height - 1.8 * m);
    c.restore();
  }

  /// Ein roter Faden quer über den Streifen: Hier könnte es anfangen.
  void anleger(Canvas c, double t) {
    final m = p.m, r = p.zettel, x = p.mitte.dx;
    c.drawLine(Offset(x, r.top), Offset(x, r.bottom), _z(rot.withValues(alpha: 0.55 + 0.25 * math.sin(t * 4)), 0.4 * m));
    for (final v in const [-1.0, 1.0]) {
      final y = v < 0 ? r.top : r.bottom;
      c.drawPath(vieleck([Offset(x - 1.6 * m, y + v * 0.4 * m), Offset(x + 1.6 * m, y + v * 0.4 * m), Offset(x, y - v * 2.2 * m)]), Paint()..color = rot);
    }
  }

  // Das Gerät.

  void geraet(Canvas c, double t) {
    final m = p.m, f = p.fenster, l = s.klingt, st = Stift(c, 66), stift = f.right - 3.6 * m, hub = f.height * 0.42, wert = l != null && l.fort < l.ziel ? l.wert(l.fort) : 0.0, y = f.center.dy - wert * hub;
    c
      ..save()
      ..clipRect(f)
      ..drawRect(f, Paint()..color = const Color(0xFFF1F8F1));
    final lauf = (l?.fort ?? 0) * p.minute;
    for (var x = stift - lauf % (p.minute / 4); x > f.left - p.minute; x -= p.minute / 4) {
      c.drawLine(Offset(x, f.top), Offset(x, f.bottom), _z(const Color(0x33C98A58), 0.14 * m));
    }
    for (var x = stift - lauf % (p.minute / 4); x < f.right; x += p.minute / 4) {
      c.drawLine(Offset(x, f.top), Offset(x, f.bottom), _z(const Color(0x33C98A58), 0.14 * m));
    }
    c.drawLine(Offset(f.left, f.center.dy), Offset(stift, f.center.dy), _z(const Color(0x33C98A58), 0.14 * m));
    if (l != null) {
      final w = Path()..moveTo(stift, y);
      for (var x = l.fort; x >= 0; x -= 0.006) {
        w.lineTo(stift - (l.fort - x) * p.minute, f.center.dy - l.wert(x) * hub);
      }
      c.drawPath(w, _z(gruen, 0.42 * m));
    }
    // Die Feder.
    final fuss = Offset(f.right + 1.2 * m, f.top + 0.4 * m), spitze = Offset(stift, y), d = spitze - fuss;
    st
      ..strich(fuss + Offset(0.5, 0.8) * m, spitze + Offset(0.5, 0.8) * m, const Color(0x44000000), 0.6 * m)
      ..metall(gedreht(vieleck([Offset(0, -0.6 * m), Offset(d.distance, -0.12 * m), Offset(d.distance, 0.12 * m), Offset(0, 0.6 * m)]), d.direction, fuss), const Color(0xFFB9BDBB), h: 0, kante: 0.06)
      ..kreis(spitze, 0.42 * m, gruen);
    c
      ..drawRect(f, Paint()..shader = ui.Gradient.linear(f.topLeft, f.bottomRight, const [Color(0x40FFFFFF), Color(0x08FFFFFF), Color(0x00FFFFFF), Color(0x1A000000)], const [0, 0.3, 0.6, 1]))
      ..restore();
    // Das Lämpchen glimmt, solange es etwas hört.
    final o = Offset(p.kasten.right - 1.2 * m, p.kasten.center.dy + 2 * m), an = wert.abs() > 0.05 || (l != null && l.fort < l.ziel);
    if (an) st.hauch(o, 3.4 * m, const Color(0x99FFC24A));
    st.koerper(kreisPfad(o, 0.7 * m), an ? const Color(0xFFFFCE5E) : const Color(0xFF6B4A22), h: 0, glanz: 0.5, kante: 0.08);
  }

  // Die Werkzeuge.

  void werkzeuge(Canvas c, {required bool bereit, required double t}) {
    final m = p.m, benutzt = s.laeuft, k = s.seitZeug / 0.75;
    double weg(double k) => k < 0.25 ? Curves.easeOut.transform(k / 0.25) : (k < 0.8 ? 1 : 1 - Curves.easeIn.transform((k - 0.8) / 0.2));
    final w = benutzt ? weg(k) : 0.0;
    final dreh = s.falsch ? math.sin(s.seitZeug * 30) * 0.8 * m : 0.0;
    Offset hin(bool gruen) {
      if (!benutzt || s.stempelt != gruen) return gruen ? p.stempel : p.rotstift;
      final ruhe = gruen ? p.stempel : p.rotstift;
      final Offset ziel;
      if (gruen) {
        ziel = Offset(p.mitte.dx + dreh, p.streifen.top + 4.9 * m - (s.falsch ? 2.5 * m : (k > 0.4 && k < 0.6 ? 0 : 1.6 * m)));
      } else if (s.falsch) {
        ziel = p.mitte + Offset(dreh, 3 * m);
      } else if (s.zuletzt != null && !s.taubGefunden) {
        final a = -2.2 + ((s.seitZeug - 0.16) / 0.5).clamp(0, 1) * 6.9;
        ziel = p.mitte + Offset(math.cos(a) * p.minute * 0.46, math.sin(a) * 4.6 * m);
      } else {
        ziel = Offset(p.mitte.dx, p.streifen.top + 2 * m + (p.streifen.height - 5.4 * m) * ((s.seitZeug - 0.16) / 0.4).clamp(0, 1));
      }
      return Offset.lerp(ruhe, ziel, w)!;
    }

    for (final gruen in const [false, true]) {
      final o = hin(gruen), an = bereit && !benutzt && (!gruen || !s.suchtAnfang);
      if (an) Stift(c, 1).hauch(gruen ? p.stempel : p.rotstift, 7.4 * m, Color.fromRGBO(255, 214, 130, 0.2 + 0.14 * math.sin(t * 4 + (gruen ? 0 : 1.6))));
      gruen ? _stempel(c, o, m) : _rotstift(c, o, m, benutzt && !s.stempelt ? w : 0);
    }
  }

  static void _stempel(Canvas c, Offset o, double m) {
    final st = Stift(c, 67);
    st
      ..koerper(eckPfad(o + Offset(0, 2.6 * m), 6.2 * m, 2.4 * m, 0.6 * m), gruen, h: 0.6 * m, glanz: 0.3)
      ..koerper(
        Path()
          ..moveTo(o.dx - 1.3 * m, o.dy + 1.4 * m)
          ..cubicTo(o.dx - 0.8 * m, o.dy - 0.4 * m, o.dx - 1 * m, o.dy - 1 * m, o.dx - 1.7 * m, o.dy - 2.4 * m)
          ..arcToPoint(o + Offset(1.7 * m, -2.4 * m), radius: Radius.circular(1.9 * m))
          ..cubicTo(o.dx + 1 * m, o.dy - 1 * m, o.dx + 0.8 * m, o.dy - 0.4 * m, o.dx + 1.3 * m, o.dy + 1.4 * m)
          ..close(),
        const Color(0xFF8A5530),
        h: 0.5 * m,
        glanz: 0.4,
      )
      ..kreis(o + Offset(-0.6, -3.4) * m, 0.5 * m, const Color(0x88FFE8C8));
  }

  /// Die Spitze ist bei [o], im Liegen liegt der Stift schräg um [o].
  static void _rotstift(Canvas c, Offset o, double m, double w) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(-0.95 + 0.25 * w)
      ..translate(-4.6 * m * (1 - w), 0);
    final st = Stift(c, 68);
    st
      ..koerper(vieleck([Offset(2.2 * m, -0.9 * m), Offset(9.6 * m, -0.9 * m), Offset(9.6 * m, 0.9 * m), Offset(2.2 * m, 0.9 * m)]), rot, h: 0.5 * m, glanz: 0.35)
      ..koerper(vieleck([Offset(0.8 * m, -0.34 * m), Offset(2.3 * m, -0.9 * m), Offset(2.3 * m, 0.9 * m), Offset(0.8 * m, 0.34 * m)]), const Color(0xFFE6C28E), h: 0.3 * m)
      ..koerper(vieleck([Offset.zero, Offset(0.9 * m, -0.36 * m), Offset(0.9 * m, 0.36 * m)]), rot, h: 0.2 * m)
      ..strich(Offset(2.6 * m, -0.3 * m), Offset(9.2 * m, -0.3 * m), const Color(0x55FFFFFF), 0.2 * m)
      ..metall(eckPfad(Offset(9.9 * m, 0), 0.9 * m, 1.8 * m, 0.2), messing, h: 0.2);
    c.restore();
  }
}
