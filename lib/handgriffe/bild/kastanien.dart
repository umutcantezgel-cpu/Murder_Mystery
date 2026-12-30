import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../stil/stil.dart';
import '../kastanien_spiel.dart';
import 'geraet.dart';
import 'stift.dart';

/// Wo die Zettel hängen, wo die Bank steht und wo die Figuren warten.
class Kastanienplan {
  Kastanienplan(Rect frei, this.g, KastanienSpiel s) : hoch = g.height > g.width * 0.9 {
    final Rect oben, unten;
    if (hoch) {
      m = math.min(g.width / 57, (g.height * 0.8 - frei.top) / 77);
      final y = frei.top + 1;
      oben = Rect.fromLTRB(2.4, y, g.width - 2.4, y + (s.sortiert ? 13 : 19) * m);
      buehne = Rect.fromLTRB(1.6, oben.bottom + 2 * m, g.width - 1.6, oben.bottom + 40 * m);
      unten = Rect.fromLTRB(2, buehne.bottom + 2 * m, g.width - 2, buehne.bottom + 16.4 * m);
    } else {
      m = math.min(g.width / 122, g.height / 57);
      final y = math.max(10.8, math.min(frei.top, 11.6)), x = g.width * 0.37;
      oben = Rect.fromLTRB(2.4, y, x - 1.6, y + (s.sortiert ? 14 : 24) * m);
      buehne = Rect.fromLTRB(x, y - 0.8, g.width - 10.5, y + 29 * m);
      unten = Rect.fromLTRB(x, buehne.bottom + 1.4 * m, g.width - 10.5, math.min(g.height - 1.4, buehne.bottom + 14.4 * m));
    }
    if (s.sortiert) {
      zettel.add(oben);
      final b = (unten.width - 2 * m) / 2;
      haufen.addAll([Rect.fromLTWH(unten.left, unten.top, b, unten.height), Rect.fromLTWH(unten.right - b, unten.top, b, unten.height)]);
    } else {
      final n = s.saetze.length, spalten = n > 3 || hoch && n > 2 ? 2 : 1, zeilen = (n / spalten).ceil(), b = oben.width / spalten, h = oben.height / zeilen;
      for (var i = 0; i < n; i++) {
        zettel.add(Rect.fromLTWH(oben.left + (i % spalten) * b, oben.top + (i ~/ spalten) * h, i == n - 1 && spalten == 2 && n.isOdd ? oben.width : b, h).deflate(0.5 * m));
      }
      final f = unten.width / s.figuren.length;
      for (var i = 0; i < s.figuren.length; i++) {
        faecher.add(Rect.fromLTWH(unten.left + i * f, unten.top, f, unten.height));
      }
    }
    k = math.min(buehne.width / 52, buehne.height / 34);
    boden = buehne.bottom - 4.4 * k;
    breit = buehne.width / k;
  }

  final Size g;
  final bool hoch;
  late final double m, k, boden, breit;
  late final Rect buehne;
  final zettel = <Rect>[], faecher = <Rect>[], haufen = <Rect>[];

  static const teil = 0.36;

  /// Von der Bühne auf den Bildschirm: Die Bank ist null, nach oben wird es kleiner.
  Offset welt(double x, double y) => Offset(buehne.left + x * k, boden + y * k);
  Offset lokal(Offset p) => Offset((p.dx - buehne.left) / k, (p.dy - boden) / k);

  double get mitte => breit * 0.445;
  double get tuer => breit - 5.4;
  double get schild => breit * 0.235;
  double get eimer => breit * 0.685;
  Offset get laterne => Offset(breit * 0.115, -20);
}

/// Wie eine Figur gerade steht.
class Kastanienhaltung {
  double x = 0, y = 0, dreh = 0, ein = 0, lauf = 0, geht = 0, zappel = 0, hut = 0, tiefer = 0, druck = 0, arm = 0, alpha = 1;
}

/// Zeichnet Figuren aus Kastanien, Eicheln und Nussschalen und die Bank, auf der sie stehen.
class Kastanienmaler {
  Kastanienmaler(this.p, this.s, {required this.dichte, required this.links, required this.rechts}) {
    grund = rastere(p.g * dichte, (c) {
      c.scale(dichte);
      _hintergrund(c);
    });
    if (!s.sortiert) {
      for (final f in s.figuren) {
        final r = p.faecher[f.nr].size;
        kleine.add(
          rastere(r * dichte, (c) {
            c.scale(dichte);
            final (b, h, _, _) = masse(f.art);
            final q = math.min((r.width - 1.6 * p.m) / b, (r.height - 5.6 * p.m) / h);
            c
              ..translate(r.width / 2, r.height - 4.2 * p.m)
              ..scale(q);
            figur(Stift(c, 5), f.art, Kastanienhaltung());
          }),
        );
      }
    }
  }

  final Kastanienplan p;
  final KastanienSpiel s;
  final double dichte;
  final String links, rechts;
  late final ui.Image grund;
  final kleine = <ui.Image>[];

  void dispose() {
    grund.dispose();
    for (final b in kleine) {
      b.dispose();
    }
  }

  static const _kastanie = Color(0xFF7A4322), _span = Color(0xFFE6CB97), _brett = Color(0xFF8A6238), tinte = Color(0xFF3A3F55);

  /// Breite, Höhe, Kopf und Auge jeder Figur.
  static (double, double, Offset, Offset) masse(Kastanienart a) => switch (a) {
    Kastanienart.mann => (13, 17.6, const Offset(0.2, -13.4), const Offset(1.6, -13.4)),
    Kastanienart.dackel => (22, 10, const Offset(8.8, -7), const Offset(9, -7.6)),
    Kastanienart.schildkroete => (21, 12, const Offset(10, -5.2), const Offset(10.6, -5.8)),
    Kastanienart.zwerg => (9, 17, const Offset(0, -10.6), const Offset(1.1, -10.8)),
    Kastanienart.kuerbis => (14, 13, const Offset(0, -10), const Offset(3, -6)),
    Kastanienart.igel => (15, 11.4, const Offset(5.4, -3.8), const Offset(5.6, -4.5)),
    Kastanienart.ente => (14, 13.4, const Offset(4.8, -10.6), const Offset(5.4, -11)),
    Kastanienart.schnecke => (18, 12.6, const Offset(8.2, -5.4), const Offset(9.6, -9.4)),
  };

  /// So liegt sie, wenn sie gefallen ist.
  static double lage(Kastanienart a) => switch (a) {
    Kastanienart.mann || Kastanienart.zwerg => -math.pi / 2,
    Kastanienart.kuerbis => math.pi * 0.55,
    _ => math.pi,
  };

  static Paint _z(Color f, double b) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = b
    ..color = f;

  // Die Figuren. Sie stehen auf null und sehen nach rechts.

  static void _nuss(Stift st, Offset o, double rx, double ry, {double dreh = 0, Color farbe = _kastanie, bool fleck = false}) {
    final w = gedreht(ovalPfad(Offset.zero, rx * 2, ry * 2), dreh, o);
    st.koerper(w, farbe, h: 0.4, glanz: 0.3, tief: 0.45);
    if (fleck) st.c.drawPath(gedreht(ovalPfad(Offset(-rx * 0.1, ry * 0.5), rx * 1.1, ry * 0.7), dreh, o), Paint()..color = const Color(0xFFD9BE93));
    st.c
      ..drawPath(gedreht(ovalPfad(Offset(-rx * 0.34, -ry * 0.48), rx * 0.62, ry * 0.3), dreh - 0.25, o), Paint()..color = const Color(0x59FFFFFF)..maskFilter = MaskFilter.blur(BlurStyle.normal, rx * 0.07))
      ..drawPath(gedreht(ovalPfad(Offset(-rx * 0.4, -ry * 0.54), rx * 0.26, ry * 0.12), dreh - 0.25, o), Paint()..color = const Color(0xB3FFFFFF));
  }

  static void _zahnstocher(Stift st, Offset a, Offset b, [double dick = 0.55]) => st.strang(Path()..moveTo(a.dx, a.dy)..lineTo(b.dx, b.dy), _span, dick, h: 0.25);

  static void _auge(Stift st, Offset o, double r) => st
    ..kreis(o, r, const Color(0xFFFBF7EC))
    ..kreis(o + Offset(r * 0.25, r * 0.1), r * 0.52, const Color(0xFF241810))
    ..kreis(o + Offset(r * 0.05, -r * 0.15), r * 0.17, const Color(0xFFFFFFFF));

  static void figur(Stift st, Kastanienart a, Kastanienhaltung q) {
    final c = st.c, w = math.sin(q.lauf), v = math.cos(q.lauf), g = q.geht, z = math.sin(q.zappel * 1.0);
    switch (a) {
      case Kastanienart.mann:
        final hub = v.abs() * 0.4 * g;
        _zahnstocher(st, Offset(-1.5, -5 - hub), Offset(-1.9 - w * 2.6 * g + z, 0));
        _zahnstocher(st, Offset(-3.2, -8.4 - hub), Offset(-6.2, -6 - hub + w * 1.6 * g - z * 1.5));
        _nuss(st, Offset(0, -7.6 - hub + q.druck * 0.4), 4.3, 3.9 - q.druck * 0.3);
        for (final y in const [-8.6, -6.4]) {
          st.kreis(Offset(1.9, y - hub), 0.36, const Color(0xFFE9D8AE));
        }
        _zahnstocher(st, Offset(1.5, -5 - hub), Offset(1.9 + w * 2.6 * g - z, 0));
        _zahnstocher(st, Offset(3.2, -8.4 - hub), Offset(6 + q.arm * 0.4, -6.2 - hub - w * 1.6 * g - q.arm * 5 + z * 1.5));
        final k = Offset(0.2, -13.4 - hub + q.druck * 0.7);
        _nuss(st, k, 2.9, 2.75);
        c.drawPath(ovalPfad(k + const Offset(0.9, 0.5), 3.5, 3.5), Paint()..color = const Color(0xFFDCC094));
        _auge(st, k + const Offset(0.3, -0.1), 0.55);
        _auge(st, k + const Offset(1.8, -0.1), 0.55);
        st.linie(Path()..moveTo(k.dx + 0.4, k.dy + 1.25)..quadraticBezierTo(k.dx + 1.2, k.dy + (q.tiefer > 0.3 ? 0.9 : 1.75), k.dx + 2, k.dy + 1.15), const Color(0xFF4A2A16), 0.24);
        c
          ..save()
          ..translate(k.dx - 0.1 + q.hut * 1.6, k.dy - 2.1 - q.hut * 6 + q.tiefer * 1.9)
          ..rotate(-0.08 + q.hut * 0.5 + q.tiefer * 0.12);
        _eichelhut(st, 3.3, 2.7);
        c.restore();
      case Kastanienart.dackel:
        c
          ..save()
          ..scale(0.92);
        for (final (i, x) in const [-6.2, -4.4, 4.2, 6.0].indexed) {
          _zahnstocher(st, Offset(x, -2.6), Offset(x + (i.isEven ? w : -w) * 1.7 * g + z * (i.isEven ? 1 : -1), 0));
        }
        _zahnstocher(st, const Offset(-8, -4.6), Offset(-10.6 + math.sin(q.zappel * 1.7) * 0.8, -8.2), 0.45);
        _nuss(st, const Offset(-5.2, -4), 3.5, 2.6);
        _nuss(st, const Offset(4.4, -4.2), 3.5, 2.6);
        _nuss(st, const Offset(-0.4, -4.1), 3.6, 2.7);
        final k = Offset(8.8, -7.4 + q.druck * 0.9 + v * 0.3 * g);
        _zahnstocher(st, const Offset(6.4, -5.2), k, 0.7);
        _nuss(st, k + const Offset(2.2, 0.5), 1.9, 1.15, farbe: const Color(0xFF94592F));
        _nuss(st, k, 2.5, 2.1);
        st.kreis(k + const Offset(4, 0.1), 0.6, const Color(0xFF1E1511));
        _auge(st, k + const Offset(0.9, -0.6), 0.55);
        c
          ..save()
          ..translate(k.dx - 0.9, k.dy - 1.2)
          ..rotate(0.25 + w * 0.3 * g + z * 0.2);
        st
          ..koerper(Path()..moveTo(0, -0.4)..quadraticBezierTo(-2.6, 0.6, -1.7, 4)..quadraticBezierTo(0.3, 4.6, 1, 1.8)..quadraticBezierTo(1, 0, 0, -0.4)..close(), const Color(0xFFB0642C), h: 0.3)
          ..linie(Path()..moveTo(-0.1, 0.1)..quadraticBezierTo(-0.8, 1.6, -0.7, 3.8), const Color(0x80502A10), 0.14);
        c
          ..restore()
          ..restore();
      case Kastanienart.schildkroete:
        c
          ..save()
          ..scale(1.2);
        final e = q.ein;
        for (final (i, x) in const [-4.6, -2.6, 3.0, 5.0].indexed) {
          final s2 = (i.isEven ? w : -w) * 1.1 * g + z * (i.isEven ? 0.9 : -0.9);
          st.koerper(gedreht(eckPfad(const Offset(0, 1.1), 1.6, 2.6, 0.7), -s2 * 0.4, Offset(x * (1 - e * 0.25), -2.4 - e * 1.9)), const Color(0xFFA9804F), h: 0.25);
        }
        st.koerper(vieleck([Offset(-6.2 + e * 2, -2.6), Offset(-8.6 + e * 3.4, -1.3 + z * 0.4), Offset(-6 + e * 2, -1.7)]), const Color(0xFFA9804F), h: 0.2);
        final k = Offset(8.4 - e * 5.6, -4.4 + v * 0.2 * g + z * 0.3);
        _zahnstocher(st, Offset(4 - e, -3), k, 1);
        _nuss(st, k, 2.1, 1.75, farbe: const Color(0xFFB98148));
        _auge(st, k + const Offset(0.6, -0.55), 0.52);
        st.linie(Path()..moveTo(k.dx + 0.8, k.dy + 0.75)..lineTo(k.dx + 1.9, k.dy + 0.45), const Color(0xFF5A3414), 0.2);
        final schale = Path()..moveTo(-6.9, -1.9)..cubicTo(-7.2, -6.6, -3.6, -9.7, 0, -9.7)..cubicTo(3.8, -9.7, 7.2, -6.6, 6.9, -1.9)..quadraticBezierTo(0, -0.9, -6.9, -1.9)..close();
        st.koerper(schale, const Color(0xFFC59660), h: 0.5, tief: 0.4);
        c
          ..save()
          ..clipPath(schale);
        for (final (x, d) in const [(-4.8, 0.7), (-2.6, 0.4), (0.0, 0.1), (2.6, -0.4), (4.8, -0.7)]) {
          final r = Path()..moveTo(x * 0.55, -9.6);
          for (var y = -9.0; y < -1; y += 1.1) {
            r.lineTo(x * (0.62 + (y + 9.6) * 0.055) + math.sin(y * 2.7 + x) * 0.34 + d, y);
          }
          c
            ..drawPath(r, _z(const Color(0x8C70451C), 0.26))
            ..drawPath(r.shift(const Offset(0.28, 0.05)), _z(const Color(0x66FFE9BF), 0.16));
        }
        for (var i = 0; i < 26; i++) {
          final o = Offset(math.sin(i * 7.3) * 6, -2.6 - (i * 1.93) % 6.6);
          c.drawPath(Path()..moveTo(o.dx - 0.6, o.dy)..quadraticBezierTo(o.dx, o.dy - 0.5, o.dx + 0.7, o.dy + 0.1), _z(const Color(0x4D70451C), 0.16));
        }
        c
          ..restore()
          ..drawPath(Path()..moveTo(-6.9, -1.9)..quadraticBezierTo(0, -0.9, 6.9, -1.9), _z(const Color(0xFFE6C28E), 0.4))
          ..restore();
      case Kastanienart.zwerg:
        final zapfen = Path()..moveTo(0, -9.4)..quadraticBezierTo(5, -6.6, 3.4, -0.6)..quadraticBezierTo(0, 0.4, -3.4, -0.6)..quadraticBezierTo(-5, -6.6, 0, -9.4)..close();
        st.koerper(zapfen, const Color(0xFF6E4B2F), h: 0.5);
        c
          ..save()
          ..clipPath(zapfen);
        for (var y = 0; y < 6; y++) {
          for (var x = -3; x < 4; x++) {
            final o = Offset(x * 1.7 + (y.isOdd ? 0.85 : 0), -0.9 - y * 1.5);
            st.koerper(Path()..moveTo(o.dx - 0.95, o.dy - 0.5)..quadraticBezierTo(o.dx, o.dy + 1.4, o.dx + 0.95, o.dy - 0.5)..quadraticBezierTo(o.dx, o.dy - 1.1, o.dx - 0.95, o.dy - 0.5)..close(), Color.lerp(const Color(0xFF8A6040), const Color(0xFFA67A50), (y + x) % 2 == 0 ? 1 : 0)!, h: 0.2);
          }
        }
        c.restore();
        final k = Offset(0, -10.6 + q.druck * 0.4);
        _nuss(st, k, 2.4, 2.2, farbe: const Color(0xFFCDA36C));
        st.koerper(Path()..moveTo(-1.7, k.dy + 0.4)..quadraticBezierTo(-2.6, k.dy + 3.4, 0.5, k.dy + 5)..quadraticBezierTo(3.4, k.dy + 3.2, 2.5, k.dy + 0.4)..quadraticBezierTo(0.5, k.dy + 1.5, -1.7, k.dy + 0.4)..close(), const Color(0xFFF1EEE6), h: 0.3);
        _nuss(st, k + const Offset(1.1, 0.5), 0.6, 0.5, farbe: const Color(0xFFE0A878));
        st
          ..kreis(k + const Offset(0.1, -0.2), 0.32, const Color(0xFF241810))
          ..kreis(k + const Offset(1.9, -0.2), 0.32, const Color(0xFF241810));
        c
          ..save()
          ..translate(0, k.dy - 1.1 - q.hut * 5)
          ..rotate(q.hut * 0.3);
        st.koerper(Path()..moveTo(-2.7, 0)..quadraticBezierTo(-1.4, -3, 0.9, -5.4)..quadraticBezierTo(1.9, -2.6, 2.8, 0)..quadraticBezierTo(0, 0.8, -2.7, 0)..close(), const Color(0xFFD0763A), h: 0.4);
        c.restore();
      case Kastanienart.kuerbis:
        for (final (x, b) in const [(-4.0, 5.4), (4.0, 5.4), (-2.2, 6.0), (2.2, 6.0), (0.0, 5.6)]) {
          st.koerper(ovalPfad(Offset(x, -5 + q.druck * 0.2), b, 10 - x.abs() * 0.5), const Color(0xFFDB8B35), h: 0.4, tief: 0.35);
        }
        st
          ..koerper(Path()..moveTo(-1.1, -9.6)..quadraticBezierTo(-0.6, -11.6, 0.4, -12.8)..lineTo(1.7, -12)..quadraticBezierTo(0.9, -11, 1.3, -9.5)..close(), const Color(0xFF6F8046), h: 0.3)
          ..kreis(const Offset(-2.6, -3.4), 0.4, const Color(0x80A65E1C))
          ..kreis(const Offset(2.9, -7.2), 0.3, const Color(0x80A65E1C));
      case Kastanienart.igel:
        c
          ..save()
          ..scale(1.16);
        final e = q.ein;
        if (e < 0.8) {
          for (final (i, x) in const [-2.8, 0.4, 3.4].indexed) {
            st.koerper(ovalPfad(Offset(x + (i.isEven ? w : -w) * 0.8 * g + z * (i.isEven ? 0.6 : -0.6), -0.7 - e * 1.4), 1.7, 1.4), const Color(0xFF8D5B37), h: 0.2);
          }
        }
        final k = Offset(5 - e * 4, -3.1 + v * 0.2 * g);
        _nuss(st, k, 2.7, 2.1, dreh: 0.2, farbe: const Color(0xFF94592F));
        st.kreis(k + const Offset(2.6, 0.4), 0.55, const Color(0xFF1E1511));
        _auge(st, k + const Offset(0.8, -0.65), 0.5);
        final o = Offset(-0.8 + e * 0.6, -4.3), r = 4.1 + e * 0.1;
        for (final (n, laenge, f) in const [(46, 1.6, Color(0xFF6B5630)), (38, 1.15, Color(0xFFA38A4E))]) {
          for (var i = 0; i < n; i++) {
            final b = i / n * 2 * math.pi, vorn = math.cos(b) > 0.62 && math.sin(b) > -0.5;
            if (vorn && e < 0.7) continue;
            final u = Offset.fromDirection(b + 0.1 * math.sin(i * 5.0));
            c.drawLine(o + u * r * 0.86, o + u * (r + laenge), _z(f, 0.34));
          }
        }
        st.koerper(kreisPfad(o, r), const Color(0xFF7D6A3A), h: 0.4);
        for (var i = 0; i < 60; i++) {
          final b = i * 2.399, d = r * math.sqrt(i / 60), q0 = o + Offset.fromDirection(b, d);
          c.drawLine(q0, q0 + Offset.fromDirection(b - 0.2, 1.1), _z(i.isEven ? const Color(0xFFB79C5C) : const Color(0xFF5A4826), 0.26));
        }
        c.restore();
      case Kastanienart.ente:
        c
          ..save()
          ..scale(1.12);
        for (final (i, x) in const [-1.2, 1.2].indexed) {
          final sch = (i.isEven ? w : -w) * 1.6 * g + z * (i.isEven ? 1 : -1);
          _zahnstocher(st, Offset(x, -2.2), Offset(x + sch, -0.3), 0.4);
          st.koerper(vieleck([Offset(x + sch - 0.6, -0.5), Offset(x + sch + 1.9, 0), Offset(x + sch - 0.6, 0.1)]), const Color(0xFFE09A3A), h: 0.15);
        }
        for (final d in const [-0.5, -0.2, 0.15]) {
          final f = Path()..moveTo(-3.6, -5)..quadraticBezierTo(-7, -6.6, -8.2, -8.6)..quadraticBezierTo(-5.4, -8, -3.2, -5.8)..close();
          st.koerper(gedreht(f.shift(const Offset(3.6, 5)), d + z * 0.1, const Offset(-3.6, -5)), const Color(0xFFE8E2D2), h: 0.2);
        }
        _nuss(st, const Offset(-0.6, -4.6), 4.7, 3.1);
        final fluegel = Path()..moveTo(1.4, -5.6)..quadraticBezierTo(-2, -7, -4.6, -4.6)..quadraticBezierTo(-1.6, -2.6, 1.4, -5.6)..close();
        st.koerper(gedreht(fluegel.shift(const Offset(-1.4, 5.6)), -z.abs() * 0.7, const Offset(1.4, -5.6)), const Color(0xFFD9CFB6), h: 0.25);
        final k = Offset(4.4 + w * 0.5 * g, -9.4 + q.druck * 1.1);
        _zahnstocher(st, const Offset(2.4, -6.2), k, 1);
        st.koerper(vieleck([k + const Offset(1.4, -0.4), k + const Offset(4.4, 0.4), k + const Offset(1.4, 1)]), const Color(0xFFE09A3A), h: 0.2);
        _nuss(st, k, 2.2, 1.95, farbe: const Color(0xFF6F7B3C));
        _auge(st, k + const Offset(0.5, -0.4), 0.55);
        c.restore();
      case Kastanienart.schnecke:
        c
          ..save()
          ..scale(1.14);
        final e = q.ein, vor = 7.4 - e * 5.4, wellt = math.sin(q.lauf * 0.5) * 0.4 * g;
        for (final d in const [-0.7, 0.8]) {
          final f = Offset(vor + 0.6 + d, -8.2 + e * 5.6 + z * 0.4);
          st
            ..strang(Path()..moveTo(vor, -4.6 + e * 2.2)..lineTo(f.dx, f.dy), const Color(0xFFD8BF98), 0.36, h: 0.15)
            ..kreis(f, 0.42, const Color(0xFF241810));
        }
        st.koerper(
          Path()
            ..moveTo(-8 + e * 4 - wellt, 0)
            ..quadraticBezierTo(-4, -2.2, 1, -2.2)
            ..quadraticBezierTo(vor - 2.4, -2.4, vor - 1.6, -4.6 + e * 2)
            ..quadraticBezierTo(vor + 0.2, -6.4 + e * 3, vor + 1.6, -4.4 + e * 2)
            ..quadraticBezierTo(vor + 1.8 + wellt, -1.4, vor + 0.4 + wellt, 0)
            ..close(),
          const Color(0xFFD8BF98),
          h: 0.4,
        );
        st.koerper(kreisPfad(const Offset(-0.8, -5.6), 4.6), const Color(0xFFC07F42), h: 0.5, tief: 0.4);
        final spirale = Path()..moveTo(-0.8, -5.6);
        for (var b = 0.0; b < 5.4 * math.pi; b += 0.2) {
          final d = 0.27 * b;
          if (d > 4.5) break;
          spirale.lineTo(-0.8 + math.cos(b) * d, -5.6 + math.sin(b) * d);
        }
        c
          ..drawPath(spirale, _z(const Color(0x99572E0E), 0.44))
          ..drawPath(spirale.shift(const Offset(-0.24, -0.22)), _z(const Color(0x66FFE4B8), 0.2))
          ..restore();
    }
  }

  static void _eichelhut(Stift st, double b, double h) {
    final hut = Path()..moveTo(-b, 0.3)..quadraticBezierTo(-b * 0.9, -h, 0, -h)..quadraticBezierTo(b * 0.9, -h, b, 0.3)..quadraticBezierTo(0, 1.1, -b, 0.3)..close();
    st.koerper(hut, const Color(0xFF9A7A48), h: 0.4, tief: 0.4);
    st.c
      ..save()
      ..clipPath(hut);
    for (var y = 0; y < 5; y++) {
      for (var x = -5; x < 6; x++) {
        st.c.drawPath(kreisPfad(Offset(x * 0.8 + (y.isOdd ? 0.4 : 0), 0.4 - y * 0.66), 0.5), _z(const Color(0x73503812), 0.14));
      }
    }
    st.c.restore();
    _zahnstocher(st, Offset(0, -h + 0.1), Offset(0.4, -h - 1.4), 0.5);
  }

  // Der Garten bei Nacht.

  void _hintergrund(Canvas c) {
    final st = Stift(c, 91), r = Offset.zero & p.g, b = p.buehne, m = p.m;
    maleHolz(st, Path()..addRect(r.inflate(1)), const Color(0xFF3F2D22), h: 0);
    c.drawRect(r, Paint()..shader = ui.Gradient.radial(b.center, p.g.longestSide * 0.7, const [Color(0x33FFC98A), Color(0x00000000), Color(0xA6060403)], const [0, 0.45, 1]));
    final rahmen = Path()..addRRect(RRect.fromRectAndRadius(b.inflate(0.5 * m), Radius.circular(1.6 * m)));
    st.schatten(rahmen, h: 1 * m);
    c
      ..save()
      ..clipPath(rahmen)
      ..drawRect(b.inflate(m), Paint()..shader = ui.Gradient.linear(b.topCenter, b.bottomCenter, const [Color(0xFF141E3A), Color(0xFF2A3A5C), Color(0xFF45507A)], const [0, 0.6, 1]));
    for (var i = 0; i < 70; i++) {
      st.kreis(Offset(st.z.zwischen(b.left, b.right), st.z.zwischen(b.top, p.boden - 12 * p.k)), st.z.zwischen(0.06, 0.2) * m, Color.fromRGBO(255, 246, 222, st.z.zwischen(0.25, 0.8)));
    }
    c
      ..translate(b.left, p.boden)
      ..scale(p.k);
    final w = p.breit;
    // Hecke, Laube und Flieder als Schatten.
    final hecke = Path()..moveTo(-2, 2)..lineTo(-2, -9);
    for (var x = -2.0; x < w + 2; x += 2.6) {
      hecke.quadraticBezierTo(x + 1.3, -11.4 - st.z.zwischen(0, 2.4), x + 2.6, -9.4 - st.z.zwischen(0, 1));
    }
    c.drawPath(hecke..lineTo(w + 3, 2)..close(), Paint()..color = const Color(0xFF17213A));
    final laube = Path()..addRect(Rect.fromLTRB(w * 0.56, -14, w * 0.74, 0))..addPolygon([Offset(w * 0.54, -14), Offset(w * 0.65, -19), Offset(w * 0.76, -14)], true);
    c
      ..drawPath(laube, Paint()..color = const Color(0xFF131B30))
      ..drawRect(Rect.fromLTWH(w * 0.62, -11.4, 2.6, 2.6), Paint()..color = const Color(0xFFE9B565))
      ..drawRect(Rect.fromLTWH(w * 0.62, -10.25, 2.6, 0.3), Paint()..color = const Color(0xFF131B30));
    for (var i = 0; i < 26; i++) {
      c.drawCircle(Offset(w * 0.3 + st.z.zwischen(-6, 6), -14 + st.z.zwischen(-5.4, 5)), st.z.zwischen(1.4, 2.8), Paint()..color = Color.lerp(const Color(0xFF1B2440), const Color(0xFF3A3560), st.z.naechste())!);
    }
    // Die Bank.
    final brett = Rect.fromLTRB(-3, 0, w + 3, 5.4);
    maleHolz(st, Path()..addRect(brett), _brett, h: 0);
    c
      ..drawRect(Rect.fromLTRB(-3, 0, w + 3, 0.5), Paint()..color = const Color(0x59FFE2B4))
      ..drawRect(Rect.fromLTRB(-3, 3.4, w + 3, 5.4), Paint()..color = const Color(0x59000000));
    if (s.proben.contains(Kastanienprobe.rufen)) _tuer(st, w);
    if (s.proben.contains(Kastanienprobe.bahn)) _halt(st);
    c.restore();
    st
      ..linie(rahmen, const Color(0xFF6A4A2E), 0.9 * m)
      ..linie(rahmen, const Color(0x66FFD9A0), 0.16 * m);
    if (s.sortiert) {
      _haufen(st, p.haufen[0], links);
      _haufen(st, p.haufen[1], rechts);
      return;
    }
    final q = p.faecher.first.expandToInclude(p.faecher.last);
    maleHolz(st, eckPfad(q.center, q.width + 1.4 * m, q.height + 0.8 * m, 1 * m), const Color(0xFF7A5231), h: 1 * m);
    for (final f in p.faecher) {
      final innen = RRect.fromRectAndRadius(f.deflate(0.55 * m), Radius.circular(0.8 * m));
      c
        ..drawRRect(innen, Paint()..shader = ui.Gradient.linear(f.topCenter, f.bottomCenter, const [Color(0xFF2E2016), Color(0xFF4F3724)]))
        ..drawRRect(innen, _z(const Color(0x40FFDDB0), 0.14 * m));
    }
  }

  /// Die Haustür und zwölf Striche davor.
  void _tuer(Stift st, double w) {
    final x = p.tuer, c = st.c;
    st
      ..koerper(eckPfad(Offset(x, -7.6), 8.6, 15.4, 0.5), const Color(0xFFCBB48A), h: 0.6)
      ..koerper(eckPfad(Offset(x, -6.6), 6, 13.2, 0.3), const Color(0xFF241A12), h: 0);
    c.drawPath(vieleck([Offset(x - 5.4, -15), Offset(x, -19.6), Offset(x + 5.4, -15)]), Paint()..color = const Color(0xFF8A4B32));
    st.linie(vieleck([Offset(x - 5.4, -15), Offset(x, -19.6), Offset(x + 5.4, -15)]), const Color(0x66FFCFA0), 0.2);
    for (var i = 0; i <= 12; i++) {
      final o = p.mitte + (x - 4.8 - p.mitte) * i / 12;
      st.strich(Offset(o, 0.9), Offset(o, i % 6 == 0 ? 3.2 : 2.1), const Color(0xE6FFF0CC), 0.24);
    }
    st.strich(Offset(p.mitte, 0.9), Offset(x - 4.8, 0.9), const Color(0xE6FFF0CC), 0.2);
  }

  /// Eine Haltestelle: Linie vier.
  void _halt(Stift st) {
    final x = p.schild;
    st
      ..strang(Path()..moveTo(x, 0)..lineTo(x, -15), const Color(0xFF8C939C), 0.6, h: 0.3)
      ..koerper(kreisPfad(Offset(x, -15.6), 3), const Color(0xFFE8C34A), h: 0.4)
      ..linie(kreisPfad(Offset(x, -15.6), 2.5), const Color(0xFF2E4A36), 0.4);
    maleText(st.c, '4', Offset(x, -15.6), 3.6, const Color(0xFF2E4A36), schrift: MSchriftFamilie.papierMaschine, dick: FontWeight.w700);
  }

  void _haufen(Stift st, Rect r, String name) {
    final m = p.m, a = Path()..addRRect(RRect.fromRectAndRadius(r.deflate(0.3 * m), Radius.circular(1.2 * m)));
    maleHolz(st, a, const Color(0xFF7A5231), h: 0.9 * m);
    final innen = RRect.fromRectAndRadius(r.deflate(1.3 * m), Radius.circular(0.7 * m));
    st.c.drawRRect(innen, Paint()..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, const [Color(0xFF2E2016), Color(0xFF4F3724)]));
    maleText(st.c, name, Offset(r.center.dx, r.bottom - 3.3 * m), math.min(2.5 * m, r.width * 1.7 / math.max(8, name.length)), const Color(0xFFF3DFBC), breite: r.width * 0.92, schrift: MSchriftFamilie.papierLesen, dick: FontWeight.w600);
  }

  // Was sich bewegt.

  static double _s(double t, double a, double b) => ((t - a) / (b - a)).clamp(0.0, 1.0);
  static double _weich(double t) => Curves.easeInOut.transform(t);

  /// Wie die Figur auf der Bank gerade steht. [gehoben] trägt sie jemand, so hoch.
  Kastanienhaltung haltung(double zeit, {double gehoben = 0}) {
    final q = Kastanienhaltung()..x = p.mitte, f = s.da, pr = s.probe, t = s.seit;
    if (f == null) return q;
    if (s.seitDa < 0.35) {
      final a = _s(s.seitDa, 0, 0.35);
      q.y = -10 * (1 - a * a);
    }
    q.y -= gehoben;
    if (gehoben > 0) q.zappel = zeit * 11;
    if (pr == null) return q;
    switch (pr) {
      case Kastanienprobe.kopf:
        q.druck = math.sin(_s(t, 0, 0.4) * math.pi);
        if (f.art.kopf == 'ein') {
          q.ein = _s(t, 0.12, 0.24) * (1 - 0.55 * _weich(_s(t, 1.4, 1.8)) - 0.45 * _weich(_s(t, 2.3, 2.7)));
        } else {
          q.druck += 0.35 * math.sin(_s(t, 0.4, 1.2) * math.pi * 5) * (1 - _s(t, 0.4, 1.2));
          q.tiefer = _weich(_s(t, 0.05, 0.2)) * (1 - _weich(_s(t, 1.7, 2.2)));
          q.arm = _s(t, 1.4, 1.7) * (1 - _s(t, 2.3, 2.7));
        }
      case Kastanienprobe.kippen:
        final a = _s(t, 0, 0.45), l = lage(f.art);
        q
          ..y = -11 * (1 - a * a) * math.sin(math.max(0.35, a) * math.pi).clamp(0.4, 1)
          ..dreh = l * _weich(a);
        if (a >= 1) q.y = -1.4 * math.sin(_s(t, 0.45, 0.65) * math.pi);
        if (s.rueckenlage) {
          if (s.seitHilfe < 9) {
            final h = s.seitHilfe;
            q
              ..dreh = l * (1 - _weich(_s(h, 0, 0.45)))
              ..y = -4 * math.sin(_s(h, 0, 0.45) * math.pi)
              ..geht = _s(h, 0.6, 0.8) * (1 - _s(h, 1.7, 1.9))
              ..lauf = h * 9
              ..x = p.mitte + 5 * (_s(h, 0.7, 1.7) - _weich(_s(h, 1.9, 2.4)));
          } else {
            q.zappel = zeit * 7;
          }
        } else if (f.art.kippen == 'selbst') {
          q
            ..zappel = t > 0.5 && t < 1.3 ? t * 16 : 0
            ..dreh = l * _weich(a) * (1 - _weich(_s(t, 1.1, 1.5)))
            ..y -= 5 * math.sin(_s(t, 1.1, 1.5) * math.pi);
        } else {
          q
            ..dreh = l * _weich(a) * (1 - _weich(_s(t, 2.5, 2.9))) + (f.art == Kastanienart.kuerbis ? 0.3 * math.sin(t * 7) * math.exp(-t * 1.4) : 0)
            ..y -= 5 * math.sin(_s(t, 2.5, 2.9) * math.pi);
        }
      case Kastanienprobe.licht:
        q.druck = 0.2 * _s(t, 0.4, 0.7) * (1 - _s(t, 2.6, 3));
      case Kastanienprobe.rufen:
        final (sieht, ende) = KastanienSpiel.dauer(f.art, pr);
        final zurueck = _s(t, ende - 0.45, ende), a = f.art.rufen == 'nie' ? 0.0 : _s(t, 0.5, sieht);
        q
          ..x = p.mitte + (p.tuer - 5.4 - masse(f.art).$1 * 0.4 - p.mitte) * a * (1 - _weich(zurueck))
          ..geht = a > 0 && a < 1 ? 1 : 0
          ..lauf = switch (f.art.rufen) {
            'blitz' => t * 34,
            'flink' => t * 13,
            _ => t * 5,
          }
          ..y = -7 * math.sin(zurueck * math.pi);
      case Kastanienprobe.streichen:
        final hin = _weich(_s(t, 0, 0.5)) - _weich(_s(t, 2.9, 3.4));
        q
          ..x = p.mitte + (p.eimer - 5 - p.mitte) * hin
          ..geht = hin > 0 && hin < 1 ? 1 : 0
          ..lauf = t * 14
          ..arm = t > 0.5 && t < 2.8 ? 0.6 + 0.5 * math.sin(t * 9) : 0;
      case Kastanienprobe.bahn:
        q
          ..y = -8 * math.sin(_s(t, 1.2, 1.7) * math.pi)
          ..alpha = t < 1.55 ? 1 : _s(t, 3.7, 4.1);
      case Kastanienprobe.hut:
        q
          ..hut = _weich(_s(t, 0, 0.25)) * (1 - _weich(_s(t, 0.9, 1.15)))
          ..arm = _s(t, 0.35, 0.6) * (1 - _s(t, 1.2, 1.5))
          ..y = -2.6 * (math.sin(_s(t, 0.4, 0.68) * math.pi) + math.sin(_s(t, 0.7, 1.05) * math.pi) * 1.5);
    }
    return q;
  }

  /// Alles auf der Bank. [laterne] ist der Ort der Lampe auf der Bühne.
  void bank(Canvas c, double zeit, Offset laterne, {double gehoben = 0, double hutHand = 0}) {
    final b = p.buehne, f = s.da, pr = s.probe, t = s.seit, w = p.breit;
    c
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(b, Radius.circular(1.2 * p.m)))
      ..translate(b.left, p.boden)
      ..scale(p.k);
    final st = Stift(c, 92);
    // Der Mond wandert, wenn jemand sehr lange braucht.
    final lang = pr == Kastanienprobe.rufen && f != null && f.art.zeit > 60 ? _s(t, 0.5, 5.6) : 0.0, nacht = f?.art.rufen == 'nacht';
    final mond = Offset(w * (0.5 + lang * (nacht ? 0.55 : 0.16)), -24.6 + (nacht ? lang * lang * 12 : lang * 1.4));
    st
      ..hauch(mond, 5.4, const Color(0x40FFF3CF))
      ..kreis(mond, 2.1, const Color(0xFFFFF3CF))
      ..kreis(mond + const Offset(0.6, -0.4), 0.5, const Color(0x40A89A70));
    if (nacht && lang > 0.6) c.drawRect(Rect.fromLTRB(0, -34, w, 0), Paint()..shader = ui.Gradient.linear(const Offset(0, -26), Offset.zero, [const Color(0x00FFB070), Color.fromRGBO(255, 176, 112, 0.5 * _s(lang, 0.6, 1))]));
    if (s.proben.contains(Kastanienprobe.streichen)) _zaun(st, f, pr == Kastanienprobe.streichen ? t : -1);
    if (s.proben.contains(Kastanienprobe.rufen)) _tuerblatt(st, pr == Kastanienprobe.rufen ? t : -1, f);
    if (f != null) {
      final q = haltung(zeit, gehoben: gehoben)..hut += hutHand;
      final tram = pr == Kastanienprobe.bahn;
      if (tram && t > 1.5 && t < 3.6) _tram(st, t, f.art);
      if (q.alpha > 0) {
        final (bb, hh, _, _) = masse(f.art);
        final oben = (-q.y / 10).clamp(0.0, 1.0);
        c.drawOval(Rect.fromCenter(center: Offset(q.x + 0.8, 0.5), width: bb * (0.9 - 0.3 * oben), height: 1.6), Paint()..color = Color.fromRGBO(0, 0, 0, 0.42 * q.alpha * (1 - 0.6 * oben))..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.5));
        if (q.alpha < 1) c.saveLayer(Rect.fromLTRB(q.x - 14, -24, q.x + 14, 4), Paint()..color = Color.fromRGBO(255, 255, 255, q.alpha));
        c
          ..save()
          ..translate(q.x, q.y + (hh - bb).clamp(0, 20) / 2 * math.sin(q.dreh).abs() - hh / 2)
          ..rotate(q.dreh)
          ..translate(0, hh / 2);
        figur(st, f.art, q);
        if (pr == Kastanienprobe.streichen && t > 0.4 && t < 2.9) {
          final o = Offset(6 + q.arm * 0.4, -6.2 - q.arm * 5);
          _zahnstocher(st, o, o + const Offset(2.4, -2), 0.5);
          st.koerper(gedreht(eckPfad(Offset.zero, 1.5, 1.6, 0.3), 0.8, o + const Offset(2.7, -2.3)), const Color(0xFFF4F1E8), h: 0.2);
        }
        c.restore();
        if (q.alpha < 1) c.restore();
      }
      if (tram && t <= 1.5) _tram(st, t, f.art);
      if (pr == Kastanienprobe.streichen && t > 0.6 && t < 2.9) {
        for (var i = 0; i < 3; i++) {
          final a = ((t - 0.6) * 0.8 + i / 3) % 1, o = Offset(q.x + 3 + a * 5 + math.sin(a * 9 + i) * 0.8, -15 - a * 8);
          c
            ..drawOval(Rect.fromCenter(center: o, width: 1.1, height: 0.85), Paint()..color = Color.fromRGBO(255, 231, 170, math.sin(a * math.pi)))
            ..drawLine(o + const Offset(0.5, 0), o + const Offset(0.5, -2.4), _z(Color.fromRGBO(255, 231, 170, math.sin(a * math.pi)), 0.2));
        }
      }
    }
    _laterne(st, laterne, zeit);
    if (pr == Kastanienprobe.licht && f != null) _nah(st, f.art, t, haltung(zeit));
    if (pr == Kastanienprobe.rufen && f != null) _uhr(st, f.art, t);
    c.restore();
  }

  void _zaun(Stift st, Kastanienfigur? f, double t) {
    final x0 = p.eimer - 1.6, fertig = f != null && f.versucht.contains(Kastanienprobe.streichen);
    for (final y in const [-6.4, -2.6]) {
      _zahnstocher(st, Offset(x0 - 0.8, y), Offset(x0 + 7.9, y), 0.7);
    }
    for (var i = 0; i < 5; i++) {
      final weiss = fertig || t > 0.9 + i * 0.36, o = Offset(x0 + 0.4 + i * 1.7, 0);
      st.koerper(Path()..moveTo(o.dx - 0.62, 0)..lineTo(o.dx - 0.62, -8)..lineTo(o.dx, -9)..lineTo(o.dx + 0.62, -8)..lineTo(o.dx + 0.62, 0)..close(), weiss ? const Color(0xFFF1EDE2) : const Color(0xFFA98A5E), h: 0.25);
    }
    // Der Eimer steht davor.
    final e = Offset(p.eimer - 3.6, 0);
    st
      ..koerper(Path()..moveTo(e.dx - 1.5, -3)..lineTo(e.dx + 1.5, -3)..lineTo(e.dx + 1.15, 0.2)..lineTo(e.dx - 1.15, 0.2)..close(), const Color(0xFF8FA0AE), h: 0.35)
      ..koerper(ovalPfad(Offset(e.dx, -3), 3, 0.9), const Color(0xFFF4F1E8), h: 0);
    if (t < 0.4 || t > 2.9) _zahnstocher(st, Offset(e.dx + 0.3, -2.8), Offset(e.dx + 1.7, -6.2), 0.5);
  }

  void _tuerblatt(Stift st, double t, Kastanienfigur? f) {
    final x = p.tuer, c = st.c, auf = t < 0 ? 0.0 : _weich(_s(t, 0, 0.3)) * (f == null ? 1 : 1 - _s(t, KastanienSpiel.dauer(f.art, Kastanienprobe.rufen).$2 - 0.4, KastanienSpiel.dauer(f.art, Kastanienprobe.rufen).$2));
    if (auf > 0) {
      c
        ..drawRect(Rect.fromLTRB(x - 3, -13.2, x + 3, 0), Paint()..color = Color.fromRGBO(255, 205, 120, 0.9 * auf))
        ..drawPath(vieleck([Offset(x - 3, 0), Offset(x + 3, 0), Offset(x - 1, 3.4), Offset(x - 10, 3.4)]), Paint()..color = Color.fromRGBO(255, 205, 120, 0.25 * auf));
      if (t < 2.4) {
        for (var i = 0; i < 3; i++) {
          final a = (t * 1.1 - i * 0.16).clamp(0.0, 1.0);
          if (a > 0 && a < 1) c.drawArc(Rect.fromCircle(center: Offset(x - 3, -9), radius: 2 + a * 9), 2.6, 1.1, false, _z(Color.fromRGBO(255, 226, 160, 0.7 * (1 - a)), 0.3));
        }
      }
    }
    final b = 6.0 * (1 - 0.78 * auf);
    st.koerper(Path()..moveTo(x + 3, -13.2)..lineTo(x + 3 - b, -13.2 + auf * 0.8)..lineTo(x + 3 - b, auf * 0.6)..lineTo(x + 3, 0)..close(), const Color(0xFF3F6A5A), h: 0.2);
    if (auf < 0.5) {
      st
        ..linie(eckPfad(Offset(x, -9.6), 3.8, 4.4, 0.2), const Color(0x66D8F0E0), 0.2)
        ..linie(eckPfad(Offset(x, -3.6), 3.8, 5, 0.2), const Color(0x66D8F0E0), 0.2)
        ..kreis(Offset(x - 2.2, -6.4), 0.42, messing);
    }
    // Die Glocke zum Läuten.
    c
      ..save()
      ..translate(x - 5.6, -12)
      ..rotate(t >= 0 ? 0.6 * math.sin(t * 22) * math.exp(-t * 3) : 0);
    st.metall(Path()..moveTo(-1.5, 2.4)..quadraticBezierTo(-1.1, 1.6, -1, 0.6)..quadraticBezierTo(0, -1, 1, 0.6)..quadraticBezierTo(1.1, 1.6, 1.5, 2.4)..close(), messing, h: 0.3);
    st.kreis(const Offset(0, 2.7), 0.45, const Color(0xFF8A6A24));
    c.restore();
  }

  void _tram(Stift st, double t, Kastanienart a) {
    final c = st.c, x = p.mitte + (_weich(_s(t, 0, 1.1)) - 1) * (p.mitte + 14) + math.pow(_s(t, 1.8, 3.4), 2) * (p.breit - p.mitte + 16);
    c
      ..save()
      ..translate(x, 0);
    for (final r in const [-6.0, 6.0]) {
      st.metall(kreisPfad(Offset(r, -1.3), 1.4), const Color(0xFF7A828B), h: 0.2);
    }
    st.koerper(eckPfad(const Offset(0, -6.6), 20, 10.6, 1.4), const Color(0xFFE8C34A), h: 0.6);
    c.drawRect(const Rect.fromLTRB(-10, -5.4, 10, -4.6), Paint()..color = const Color(0xFF2E4A36));
    for (final f in const [-6.6, 0.0, 6.6]) {
      final r = eckPfad(Offset(f, -8.4), 4.8, 4.2, 0.4);
      c
        ..drawPath(r, Paint()..color = const Color(0xFFFFE9B0))
        ..save()
        ..clipPath(r);
      if (f == 0 && t > 1.5) {
        c
          ..translate(0, 3.4)
          ..scale(0.8);
        figur(st, a, Kastanienhaltung());
      }
      c.restore();
      st.linie(r, const Color(0xFF2E4A36), 0.26);
    }
    st.koerper(eckPfad(const Offset(0, -12.5), 17, 1.2, 0.5), const Color(0xFFD9D2C0), h: 0.2);
    maleText(c, '4', const Offset(0, -3.1), 2.4, const Color(0xFF2E4A36), schrift: MSchriftFamilie.papierMaschine, dick: FontWeight.w700);
    c.restore();
    // Die Uhr an der Haltestelle: auf die Minute.
    final u = Offset(p.schild, -22.4), g = _s(t, 0, 0.3) * (1 - _s(t, 3.6, 4));
    if (g <= 0) return;
    c
      ..save()
      ..translate(u.dx, u.dy)
      ..scale(g);
    st
      ..metall(kreisPfad(Offset.zero, 3.2), messing, h: 0.4)
      ..kreis(Offset.zero, 2.7, const Color(0xFFF7F0DC))
      ..strich(Offset.zero, const Offset(0.02, -1.5), const Color(0xFF241810), 0.4)
      ..strich(Offset.zero, Offset.fromDirection(-math.pi / 2 - 0.5 * (1 - _s(t, 0, 1.1)), 2.2), const Color(0xFF241810), 0.28);
    if (t > 1.1) st.linie(kreisPfad(Offset.zero, 3.6), Color.fromRGBO(255, 226, 150, 0.9 * (1 - _s(t, 1.1, 1.9))), 0.5);
    c.restore();
  }

  void _laterne(Stift st, Offset o, double zeit) {
    final c = st.c, an = p.laterne;
    c.drawLine(Offset(an.dx, -31), Offset(o.dx, o.dy - 3.6), _z(const Color(0xFFB9A27A), 0.26));
    c.drawCircle(o, 15, Paint()..blendMode = BlendMode.plus..shader = ui.Gradient.radial(o, 15, const [Color(0x66FFB65C), Color(0x1FFF9A3C), Color(0x00000000)], const [0, 0.45, 1]));
    st
      ..linie(Path()..addArc(Rect.fromCenter(center: o + const Offset(0, -2.4), width: 3.2, height: 2.8), math.pi, math.pi), const Color(0xFF3E3A34), 0.3)
      ..koerper(vieleck([o + const Offset(-1.7, -1.9), o + const Offset(-1, -3), o + const Offset(1, -3), o + const Offset(1.7, -1.9)]), const Color(0xFF3E3A34), h: 0.2)
      ..koerper(eckPfad(o + const Offset(0, 2.3), 3.8, 0.9, 0.3), const Color(0xFF3E3A34), h: 0.2);
    final glas = eckPfad(o, 3, 3.8, 0.5);
    c
      ..drawPath(glas, Paint()..shader = ui.Gradient.radial(o + const Offset(0, 0.5), 2.6, const [Color(0xFFFFF2C0), Color(0xFFFFB84E), Color(0xFFB86A1E)], const [0, 0.5, 1]))
      ..drawPath(glas, _z(const Color(0xFF3E3A34), 0.24));
    final h = 1.5 + 0.2 * math.sin(zeit * 9) + 0.1 * math.sin(zeit * 23);
    c.drawPath(Path()..moveTo(o.dx - 0.5, o.dy + 1.3)..quadraticBezierTo(o.dx - 0.4, o.dy + 0.2, o.dx, o.dy + 1.3 - h)..quadraticBezierTo(o.dx + 0.4, o.dy + 0.2, o.dx + 0.5, o.dy + 1.3)..close(), Paint()..color = const Color(0xFFFFFBE6));
  }

  /// Ein Auge aus der Nähe: Von wo kommt das Lid?
  void _nah(Stift st, Kastanienart a, double t, Kastanienhaltung q) {
    final c = st.c, g = Curves.easeOutBack.transform(_s(t, 0.35, 0.65)) * (1 - _s(t, 3, 3.25));
    if (g <= 0) return;
    final auge = masse(a).$4 + Offset(q.x, q.y), links = masse(a).$4.dx > 7, m = links ? Offset(math.max(12, q.x - 6), -20.4) : Offset(math.min(p.breit - 11, q.x + 15), -20.4);
    c
      ..drawPath(vieleck([auge, m + Offset(links ? 6 : -6, 3.6), m + Offset(links ? 3 : -3, 7)]), Paint()..color = Color.fromRGBO(255, 226, 170, 0.22 * g))
      ..save()
      ..translate(m.dx, m.dy)
      ..scale(g);
    final haut = switch (a) {
      Kastanienart.schildkroete => const Color(0xFFB98148),
      Kastanienart.zwerg => const Color(0xFFCDA36C),
      Kastanienart.kuerbis => const Color(0xFFDB8B35),
      Kastanienart.ente => const Color(0xFF6F7B3C),
      Kastanienart.schnecke => const Color(0xFFD8BF98),
      Kastanienart.mann => const Color(0xFFDCC094),
      _ => const Color(0xFF94592F),
    };
    st.metall(kreisPfad(Offset.zero, 8.2), messing, h: 0.7);
    c
      ..save()
      ..clipPath(kreisPfad(Offset.zero, 7.3))
      ..drawCircle(Offset.zero, 7.4, Paint()..shader = ui.Gradient.radial(const Offset(-3, -3), 11, [ton(haut, 0.3), haut, ton(haut, -0.4)], const [0, 0.5, 1]));
    for (var i = 0; i < 40; i++) {
      final o = Offset(math.sin(i * 4.1) * 7, math.cos(i * 6.7) * 7);
      c.drawPath(Path()..moveTo(o.dx - 0.8, o.dy)..quadraticBezierTo(o.dx, o.dy - 0.4, o.dx + 0.9, o.dy + 0.1), _z(ton(haut, i.isEven ? -0.3 : 0.25).withValues(alpha: 0.5), 0.14));
    }
    switch (a) {
      case Kastanienart.kuerbis:
        st
          ..kreis(const Offset(0.4, 0.3), 1.4, ton(haut, -0.25))
          ..kreis(const Offset(0.1, 0), 1.1, ton(haut, 0.2));
      case Kastanienart.schnecke:
        st
          ..strang(Path()..moveTo(-1, 8)..quadraticBezierTo(0.8, 3, 0.2, 0), ton(haut, -0.1), 3, h: 0.3)
          ..kreis(const Offset(0.2, -1), 2.3, ton(haut, 0.15))
          ..kreis(const Offset(0.4, -1.1), 1.4, const Color(0xFF241810))
          ..kreis(const Offset(-0.1, -1.6), 0.4, const Color(0xFFFFFFFF));
      default:
        final mandel = Path()..moveTo(-5.2, 0)..quadraticBezierTo(0, -5.6, 5.2, 0)..quadraticBezierTo(0, 5.6, -5.2, 0)..close(), gemalt = a == Kastanienart.zwerg;
        c
          ..drawPath(mandel, Paint()..color = const Color(0xFFFBF7EC))
          ..save()
          ..clipPath(mandel);
        final eng = 1 - 0.35 * _s(t, 0.6, 0.9);
        st
          ..kreis(Offset.zero, 2.5, gemalt ? const Color(0xFF3F6E8C) : const Color(0xFF6A4A22))
          ..kreis(Offset.zero, 1.5 * (gemalt ? 1 : eng), const Color(0xFF17100A))
          ..kreis(const Offset(-0.8, -0.9), 0.55, const Color(0xFFFFFFFF));
        if (gemalt) {
          for (var i = 0; i < 5; i++) {
            c.drawLine(Offset(-4 + i * 1.8, -2.4), Offset(-3.4 + i * 1.8, 2), _z(const Color(0x33503A20), 0.12));
          }
        } else {
          double zu(double von) => math.sin(_s(t, von, von + 0.62) * math.pi);
          final z = math.max(zu(0.95), zu(1.75)), lid = ton(haut, 0.12);
          if (a.licht == 'unten') {
            final y = 5.8 - z * 10.4;
            c
              ..drawPath(Path()..moveTo(-6, 7)..lineTo(-6, y + 1)..quadraticBezierTo(0, y - 1.6, 6, y + 1)..lineTo(6, 7)..close(), Paint()..color = lid)
              ..drawPath(Path()..moveTo(-6, y + 1)..quadraticBezierTo(0, y - 1.6, 6, y + 1), _z(ton(haut, -0.5), 0.36));
          } else {
            final y = -5.8 + z * 10.4;
            c
              ..drawPath(Path()..moveTo(-6, -7)..lineTo(-6, y - 1)..quadraticBezierTo(0, y + 1.6, 6, y - 1)..lineTo(6, -7)..close(), Paint()..color = lid)
              ..drawPath(Path()..moveTo(-6, y - 1)..quadraticBezierTo(0, y + 1.6, 6, y - 1), _z(ton(haut, -0.5), 0.36));
          }
        }
        c.restore();
        st.linie(mandel, ton(haut, -0.55), 0.4);
    }
    c
      ..restore()
      ..restore();
  }

  /// Die Stoppuhr: Der Zeiger läuft, solange jemand unterwegs ist.
  void _uhr(Stift st, Kastanienart a, double t) {
    final (sieht, ende) = KastanienSpiel.dauer(a, Kastanienprobe.rufen);
    final c = st.c, g = Curves.easeOutBack.transform(_s(t, 0, 0.3)) * (1 - _s(t, ende - 0.3, ende));
    if (g <= 0) return;
    final f = _s(t, 0.5, sieht), dreh = a.zeit > 60 ? f * a.zeit / 3600 : (a.zeit == 0 ? f * 0.45 : f * a.zeit / 60);
    c
      ..save()
      ..translate(p.mitte - 2, -23)
      ..scale(g);
    st
      ..metall(eckPfad(const Offset(0, -5.6), 1.2, 1.4, 0.2), messing, h: 0.2)
      ..metall(kreisPfad(Offset.zero, 5), messing, h: 0.6)
      ..kreis(Offset.zero, 4.3, const Color(0xFFF7F0DC));
    if (f > 0) c.drawPath(Path()..moveTo(0, 0)..arcTo(Rect.fromCircle(center: Offset.zero, radius: 3.9), -math.pi / 2, math.min(dreh, 0.9999) * 2 * math.pi, false)..close(), Paint()..color = const Color(0x66E09A3A));
    for (var i = 0; i < 12; i++) {
      final u = Offset.fromDirection(i / 12 * 2 * math.pi);
      st.strich(u * 3.4, u * 4, const Color(0xFF3A2E22), i % 3 == 0 ? 0.32 : 0.16);
    }
    if (a.zeit > 60) st.strich(Offset.zero, Offset.fromDirection(-math.pi / 2 + dreh / 12 * 2 * math.pi, 2.2), const Color(0xFF241810), 0.44);
    st
      ..strich(Offset.zero, Offset.fromDirection(-math.pi / 2 + dreh * 2 * math.pi, 3.5), const Color(0xFFB4562A), 0.32)
      ..kreis(Offset.zero, 0.4, const Color(0xFF241810));
    c.restore();
  }

  // Zettel, Regal und Haufen.

  void zettel(Canvas c, Rect r, String text, {bool? stand, bool an = false, double dreh = 0, double zeit = 0, double alpha = 1}) {
    final st = Stift(c, 93), m = p.m;
    if (alpha < 1) c.saveLayer(r.inflate(4 * m), Paint()..color = Color.fromRGBO(255, 255, 255, alpha));
    c
      ..save()
      ..translate(r.center.dx, r.center.dy)
      ..rotate(dreh);
    final b = eckPfad(Offset.zero, r.width, r.height, 0.3 * m);
    st.papier(b, stand == false ? const Color(0xFFD8CDB4) : const Color(0xFFF6EBCF), h: 0.7 * m, fasern: 16);
    if (an) st.linie(b, Color.fromRGBO(255, 206, 110, 0.6 + 0.3 * math.sin(zeit * 4)), 0.5 * m);
    st.kreis(Offset(0, -r.height / 2 + 0.9 * m), 0.65 * m, messing);
    final breit = r.width - 2.4 * m, platz = math.sqrt(breit * (r.height - 1.6 * m) / math.max(12, text.length)) * 1.32, grad = math.min(platz, (s.sortiert ? 3.5 : 2.75) * m);
    maleText(c, text, Offset(0, 0.5 * m), grad, stand == false ? const Color(0x993A3F55) : tinte, breite: breit, schrift: MSchriftFamilie.papierHand, dick: FontWeight.w700, zeile: 1.02);
    if (stand != null) {
      final o = Offset(r.width / 2 - 1.5 * m, r.height / 2 - 1.3 * m);
      if (stand) {
        st.linie(Path()..moveTo(o.dx - 1.4 * m, o.dy)..lineTo(o.dx - 0.4 * m, o.dy + 1.2 * m)..lineTo(o.dx + 1.5 * m, o.dy - 1.6 * m), const Color(0xFF3B7A4A), 0.7 * m);
      } else {
        st
          ..strich(o + Offset(-1.2, -1.2) * m, o + Offset(1.2, 1.2) * m, const Color(0xFFA85A34), 0.6 * m)
          ..strich(o + Offset(1.2, -1.2) * m, o + Offset(-1.2, 1.2) * m, const Color(0xFFA85A34), 0.6 * m);
      }
    }
    c.restore();
    if (alpha < 1) c.restore();
  }

  void regal(Canvas c, double zeit) {
    final m = p.m;
    for (final f in s.figuren) {
      final r = p.faecher[f.nr], da = s.da == f, raus = f.versucht.isNotEmpty && s.saetze.any((x) => s.stand(f, x) == false);
      c.drawImageRect(kleine[f.nr], Rect.fromLTWH(0, 0, kleine[f.nr].width.toDouble(), kleine[f.nr].height.toDouble()), r, Paint()..filterQuality = FilterQuality.medium..color = Color.fromRGBO(255, 255, 255, da ? 0.16 : (raus ? 0.5 : 1)));
      maleText(c, f.name, Offset(r.center.dx, r.bottom - 2.5 * m), math.min(2.1 * m, r.width * 1.66 / math.max(6, f.name.length)), raus ? const Color(0x99F3DFBC) : const Color(0xFFF3DFBC), schrift: MSchriftFamilie.papierLesen, dick: FontWeight.w600);
      if (da) c.drawRRect(RRect.fromRectAndRadius(r.deflate(0.5 * m), Radius.circular(0.8 * m)), _z(Color.fromRGBO(255, 206, 110, 0.55 + 0.25 * math.sin(zeit * 4)), 0.36 * m));
      if (raus) {
        final o = Offset(r.right - 2.6 * m, r.top + 2.6 * m);
        c
          ..drawLine(o + Offset(-1, -1) * m, o + Offset(1, 1) * m, _z(const Color(0xFFD9824E), 0.5 * m))
          ..drawLine(o + Offset(1, -1) * m, o + Offset(-1, 1) * m, _z(const Color(0xFFD9824E), 0.5 * m));
      }
    }
  }

  /// Die beiden Haufen, darauf so viele Zettel, wie schon dort liegen.
  void haufen(Canvas c, double zeit) {
    final m = p.m, st = Stift(c, 94);
    for (final (i, r) in p.haufen.indexed) {
      final auf = s.saetze.where((x) => x.sortiert && s.figuren.first.passt(x) == (i == 0)).toList();
      for (final (n, x) in auf.indexed) {
        if (x == s.abgelegt && s.seitSatz < 0.4) continue;
        st.papier(gedreht(eckPfad(Offset.zero, 9 * m, 4.2 * m, 0.2 * m), math.sin(x.nr * 2.3) * 0.2, Offset(r.center.dx + math.sin(x.nr * 5.1) * r.width * 0.16, r.top + 5.6 * m - n * 0.5 * m)), const Color(0xFFF6EBCF), h: 0.4 * m, fasern: 6);
      }
      if (s.darfSortieren) c.drawRRect(RRect.fromRectAndRadius(r.deflate(0.3 * m), Radius.circular(1.2 * m)), _z(Color.fromRGBO(255, 206, 110, 0.55 + 0.3 * math.sin(zeit * 4)), 0.5 * m));
    }
  }
}
