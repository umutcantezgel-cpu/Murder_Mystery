import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../stil/stil.dart';
import '../packen_spiel.dart';
import 'geraet.dart';
import 'packdinge.dart';
import 'stift.dart';
import 'stoffe.dart';

/// Wo der Koffer steht, wie groß ein Kästchen darin ist und wo die Dinge herumliegen.
class Packplan {
  Packplan(Rect frei, this.g, PackSpiel s) : hoch = g.height > g.width * 0.9 {
    if (hoch) {
      final oben = frei.top + 11.4, unten = g.height * 0.8;
      k = math.min((g.width - 8.4) / s.breite, (unten - oben) * 0.55 / s.hoehe);
      kasten = Rect.fromLTWH((g.width - k * s.breite) / 2, oben, k * s.breite, k * s.hoehe);
      tisch = Rect.fromLTRB(1.6, kasten.bottom + wand + 4.4, g.width - 1.6, unten);
    } else {
      k = math.min((g.height - 15.2) / s.hoehe, g.width * 0.45 / s.breite);
      final b = k * s.breite, h = k * s.hoehe;
      kasten = Rect.fromLTWH(g.width - 11.4 - b, 8.6 + math.max(0, (g.height - 15.2 - h) / 2), b, h);
      tisch = Rect.fromLTRB(1.8, math.min(frei.top + 0.6, 11.6), kasten.left - wand - 2.2, g.height * 0.725);
    }
    _verteile(s);
  }

  final Size g;
  final bool hoch;
  late final Rect kasten, tisch;

  /// Einheiten je Kästchen: im Koffer und draußen.
  late final double k;
  double klein = 1;
  static const wand = 1.7;

  /// So viel der Breite bekommen im Querformat die Meldungen.
  static const teil = 0.36;

  /// Die Mitte von jedem Ding, solange es draußen liegt.
  final daheim = <Offset>[];

  /// Reihe für Reihe, das Große zuerst, und alles so groß wie möglich.
  void _verteile(PackSpiel s) {
    final reihe = [...s.dinge]
      ..sort((p, q) {
        final (_, a) = p.form.mass(p.dreh0);
        final (_, b) = q.form.mass(q.dreh0);
        return a != b ? b - a : (p.form.groesse != q.form.groesse ? q.form.groesse - p.form.groesse : p.nr - q.nr);
      });
    List<List<Packding>>? zeilen(double m) {
      final r = <List<Packding>>[];
      var x = double.infinity, y = 0.0;
      for (final d in reihe) {
        final (b, h) = d.form.mass(d.dreh0);
        if (x + b * m > tisch.width) {
          r.add([]);
          x = 0;
          y += h * m + m * 0.3;
        }
        r.last.add(d);
        x += b * m + m * 0.35;
      }
      return y - m * 0.3 <= tisch.height ? r : null;
    }

    var m = k * 0.86, r = zeilen(m);
    while (r == null && m > 0.8) {
      m *= 0.97;
      r = zeilen(m);
    }
    klein = m;
    daheim.addAll(List.filled(s.dinge.length, tisch.center));
    if (r == null) return;
    double hoehe(List<Packding> z) => z.map((d) => d.form.mass(d.dreh0).$2).reduce(math.max) * m;
    final uebrig = tisch.height - r.fold(0.0, (n, z) => n + hoehe(z)), luft = math.min(uebrig / r.length, m * 1.1);
    var y = tisch.top + (uebrig - luft * r.length) / 2 + luft / 2;
    for (final z in r) {
      final voll = z.fold(0.0, (n, d) => n + d.form.mass(d.dreh0).$1 * m), l = math.min((tisch.width - voll) / z.length, m * 1.6);
      var x = tisch.left + (tisch.width - voll - l * z.length) / 2 + l / 2;
      final h = hoehe(z);
      for (final d in z) {
        final (b, dh) = d.form.mass(d.dreh0);
        // Nicht ganz in Reih und Glied.
        final wackel = math.Random(d.nr * 7 + 1), fein = Offset(wackel.nextDouble() - 0.5, wackel.nextDouble() - 0.5);
        daheim[d.nr] = Offset(x + b * m / 2 + fein.dx * l * 0.4, y + h / 2 + fein.dy * (h - dh * m + luft * 0.5));
        x += b * m + l;
      }
      y += h + luft;
    }
  }

  /// Die Mitte eines Dings, das an [x], [y] im Koffer liegt.
  Offset mitte(Packding d, num x, num y, int dreh) {
    final (b, h) = d.form.mass(dreh);
    return kasten.topLeft + Offset((x + b / 2) * k, (y + h / 2) * k);
  }

  /// In welchem Kästchen die linke obere Ecke läge, wenn die Mitte des Dings bei [m] ist.
  Offset ecke(Packding d, Offset m, int dreh) {
    final (b, h) = d.form.mass(dreh);
    return (m - kasten.topLeft) / k - Offset(b / 2, h / 2);
  }

  /// Der Deckel, um [w] aufgeklappt, leicht von oben gesehen. Null heißt zu.
  Matrix4 deckel(double w) {
    final a = aussen, c = a.center, q = math.sin(w) / 300;
    return Matrix4(1, 0, 0, 0, -c.dx * q, math.cos(w) - c.dy * q, 0, -q, 0, 0, 1, 0, a.left, a.top, 0, 1);
  }

  Rect get aussen => kasten.inflate(wand);

  /// Ganz offen.
  static const offen = 1.7;
}

/// Zeichnet den Koffer, seinen Deckel und alles, was hinein soll.
class Packmaler {
  Packmaler(this.p, this.s, this.stoffe, {required this.dichte, required String zettel}) : _dinge = Packdinge(stoffe) {
    final a = p.aussen;
    grund = rastere(p.g * dichte, (c) {
      c.scale(dichte);
      _decke(c);
      _koffer(c);
    });
    ui.Image lage(void Function(Canvas c, Size g) male) => rastere(a.size * dichte, (c) {
      c.scale(dichte);
      male(c, a.size);
    });
    innen = lage(_innen);
    aussen = lage((c, g) => _aussen(c, g, zettel));
    for (final d in s.dinge) {
      bilder.add(_vorrat[(d.was, d.farbe, d.klein || d.was == 'hemd' ? d.nr : 0)] ??= Packdinge.bild(_dinge, d.was, d.form.mass(0), p.k / 10 * dichte, farbe: d.farbe, nr: d.nr));
    }
  }

  final Packplan p;
  final PackSpiel s;
  final Stoffe stoffe;
  final double dichte;
  final Packdinge _dinge;
  final _vorrat = <(String, int?, int), ui.Image>{};
  final bilder = <ui.Image>[];
  late final ui.Image grund, innen, aussen;

  void dispose() {
    for (final b in [grund, innen, aussen, ..._vorrat.values]) {
      b.dispose();
    }
  }

  static const _leder = Color(0xFF8A5530), _futter = Color(0xFFD8C9A6), _futter2 = Color(0xFFC3B592);

  static Paint _z(Color f, double b, {bool rund = true}) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = rund ? StrokeCap.round : StrokeCap.butt
    ..strokeWidth = b
    ..color = f;

  static void _naht(Canvas c, Path p, Color f, {double b = 0.22}) {
    for (final m in p.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 1.15) {
        c.drawPath(m.extractPath(d, d + 0.7), _z(f, b));
      }
    }
  }

  /// Eine Wolldecke, darauf liegt alles.
  void _decke(Canvas c) {
    final r = Offset.zero & p.g, z = math.Random(8);
    c
      ..drawRect(r, stoffe.pinsel('filz', const Color(0xFF35505A), mass: 0.5))
      ..drawRect(r, Paint()..shader = ui.Gradient.radial(p.kasten.center, p.g.longestSide * 0.75, const [Color(0x2EFFE2B0), Color(0x00000000), Color(0x8C05080C)], const [0, 0.45, 1]));
    // Zwei gewebte Streifen am Rand der Decke.
    final hoch = p.hoch;
    for (final (o, b, f) in const [(2.2, 1.5, Color(0x66D9A94E)), (4.4, 0.6, Color(0x66EFE3C6)), (5.6, 0.6, Color(0x66EFE3C6))]) {
      c.drawRect(hoch ? Rect.fromLTWH(0, p.g.height - o - b - 2, p.g.width, b) : Rect.fromLTWH(p.g.width - o - b, 0, b, p.g.height), Paint()..color = f);
    }
    for (var i = 0; i < 7; i++) {
      final a = Offset(z.nextDouble() * p.g.width, z.nextDouble() * p.g.height), w = z.nextDouble() * 1.2 - 0.6, l = 14 + z.nextDouble() * 22, e = a + Offset(math.cos(w), math.sin(w)) * l;
      final falte = Path()
        ..moveTo(a.dx, a.dy)
        ..quadraticBezierTo((a.dx + e.dx) / 2 + 2, (a.dy + e.dy) / 2 - 2.6, e.dx, e.dy);
      c
        ..drawPath(falte, _z(const Color(0x33000000), 1.8)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.8))
        ..drawPath(falte.shift(const Offset(0.4, 1.3)), _z(const Color(0x1FFFFFFF), 1)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.6));
    }
  }

  void _koffer(Canvas c) {
    final st = Stift(c, 12), a = p.aussen, k = p.kasten, m = a.center.dx;
    // Der Griff vorn.
    final griff = Path()
      ..moveTo(m - 6.4, a.bottom - 0.4)
      ..cubicTo(m - 6, a.bottom + 3.8, m + 6, a.bottom + 3.8, m + 6.4, a.bottom - 0.4);
    st
      ..strang(griff, ton(_leder, -0.3), 1.9, h: 1)
      ..koerper(eckPfad(a.center, a.width, a.height, 1.8), _leder, h: 1.8, glanz: 0.24, kante: 0.35);
    c.drawPath(eckPfad(a.center, a.width, a.height, 1.8), stoffe.pinsel('leder', _leder, mass: 0.42)..blendMode = BlendMode.softLight);
    _naht(c, eckPfad(a.center, a.width - 1, a.height - 1, 1.5), const Color(0xCCEBCF9A));
    for (final o in [a.topLeft, a.topRight, a.bottomLeft, a.bottomRight]) {
      final v = Offset(o.dx < m ? 1 : -1, o.dy < a.center.dy ? 1 : -1);
      st.metall(
        Path()
          ..moveTo(o.dx - v.dx * 0.2, o.dy - v.dy * 0.2)
          ..lineTo(o.dx + v.dx * 3.2, o.dy - v.dy * 0.2)
          ..quadraticBezierTo(o.dx + v.dx * 2.6, o.dy + v.dy * 2.6, o.dx - v.dx * 0.2, o.dy + v.dy * 3.2)
          ..close(),
        messing,
        h: 0.3,
      );
    }
    for (final v in const [-1.0, 1.0]) {
      st
        ..metall(eckPfad(Offset(m + v * 6.4, a.bottom - 0.5), 2.2, 1.4, 0.3), messing, h: 0.2)
        ..metall(eckPfad(Offset(m + v * a.width * 0.33, a.bottom - 0.5), 4, 1.5, 0.3), messing, h: 0.3);
      // Scharniere hinten.
      st.metall(eckPfad(Offset(m + v * a.width * 0.3, a.top + 0.5), 5, 1.1, 0.3), messing, h: 0.2);
    }
    // Das Futter, Kästchen für Kästchen.
    c
      ..save()
      ..clipPath(eckPfad(k.center, k.width, k.height, 0.5))
      ..drawRect(k, stoffe.pinsel('baumwolle', _futter, mass: 0.42));
    for (var y = 0; y < s.hoehe; y++) {
      for (var x = 0; x < s.breite; x++) {
        final f = Rect.fromLTWH(k.left + x * p.k, k.top + y * p.k, p.k, p.k);
        if ((x + y).isOdd) c.drawRect(f, stoffe.pinsel('baumwolle', _futter2, mass: 0.42));
        // Ein kleines Blümchen in jedem.
        for (var i = 0; i < 4; i++) {
          c.drawCircle(f.center + Offset(math.cos(i * math.pi / 2 + 0.78), math.sin(i * math.pi / 2 + 0.78)) * 0.5, 0.36, Paint()..color = const Color(0x4D8C4A3A));
        }
        c.drawCircle(f.center, 0.25, Paint()..color = const Color(0x80D9A94E));
      }
    }
    for (var x = 1; x < s.breite; x++) {
      _naht(c, Path()..moveTo(k.left + x * p.k, k.top)..lineTo(k.left + x * p.k, k.bottom), const Color(0x806A5430), b: 0.16);
    }
    for (var y = 1; y < s.hoehe; y++) {
      _naht(c, Path()..moveTo(k.left, k.top + y * p.k)..lineTo(k.right, k.top + y * p.k), const Color(0x806A5430), b: 0.16);
    }
    // Die Wände werfen Schatten nach innen.
    c.drawPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(k.inflate(6))
        ..addPath(eckPfad(k.center.translate(0.9, 1.3), k.width, k.height, 0.8), Offset.zero),
      Paint()
        ..color = const Color(0x8C1A0E06)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1),
    );
    c.restore();
    st.linie(eckPfad(k.center, k.width, k.height, 0.5), const Color(0xCC3A2212), 0.3);
  }

  /// Der Deckel von innen: Futter, ein Fach mit Gummizug und zwei Bänder. Das Scharnier ist oben.
  void _innen(Canvas c, Size g) {
    final st = Stift(c, 5), r = Offset.zero & g;
    st.koerper(eckPfad(r.center, g.width, g.height, 1.8), ton(_leder, -0.14), h: 0, kante: 0.4);
    final f = r.deflate(1.5);
    c
      ..drawPath(eckPfad(f.center, f.width, f.height, 0.8), stoffe.pinsel('baumwolle', _futter, mass: 0.42))
      ..drawPath(eckPfad(f.center, f.width, f.height, 0.8), Paint()..shader = ui.Gradient.linear(f.topCenter, f.bottomCenter, const [Color(0x4D1A0E06), Color(0x141A0E06)]));
    // Das Fach: gerafft, der Gummizug zeigt vom Scharnier weg.
    final fach = Rect.fromLTRB(f.left + 1, f.top + 1, f.right - 1, f.top + f.height * 0.66);
    st.koerper(eckPfad(fach.center, fach.width, fach.height, 0.6), const Color(0xFFB9A67E), h: 0.5, kante: 0.2);
    for (var x = fach.left + 1.4; x < fach.right - 0.6; x += 1.9) {
      c
        ..drawLine(Offset(x, fach.bottom - 0.4), Offset(x + 0.3, fach.top + fach.height * 0.4), _z(const Color(0x33402810), 0.5))
        ..drawLine(Offset(x + 0.6, fach.bottom - 0.4), Offset(x + 0.8, fach.top + fach.height * 0.5), _z(const Color(0x33FFFFFF), 0.4));
    }
    st.koerper(eckPfad(Offset(fach.center.dx, fach.bottom - 0.5), fach.width, 1.6, 0.6), const Color(0xFF8C4A3A), h: 0.4, kante: 0.2);
    _naht(c, eckPfad(f.center, f.width - 0.8, f.height - 0.8, 0.7), const Color(0xB38A6A3A));
  }

  /// Der Deckel von außen: Leder, zwei Riemen, ein paar Aufkleber von früher und ein Schild.
  void _aussen(Canvas c, Size g, String zettel) {
    final st = Stift(c, 6), r = Offset.zero & g, pfad = eckPfad(r.center, g.width, g.height, 2);
    st.koerper(pfad, _leder, h: 0, glanz: 0.26, tief: 0.3, kante: 0.5);
    c.drawPath(pfad, stoffe.pinsel('leder', _leder, mass: 0.42)..blendMode = BlendMode.softLight);
    _naht(c, eckPfad(r.center, g.width - 1.8, g.height - 1.8, 1.4), const Color(0xCCEBCF9A));
    // Aufkleber.
    c.save();
    c.clipPath(pfad);
    void kleber(Offset o, double w, double b, double h, Color f, void Function() darauf) {
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..rotate(w);
      st.papier(eckPfad(Offset.zero, b, h, 0.5), f, h: 0.15, fasern: 5);
      darauf();
      c.restore();
    }

    final e = g.shortestSide / 40;
    kleber(Offset(g.width * 0.2, g.height * 0.2), -0.16, 9 * e, 7 * e, const Color(0xFFBFD6DC), () {
      // Ein Leuchtturm.
      c
        ..drawRect(Rect.fromLTRB(-4.2 * e, 1.6 * e, 4.2 * e, 3.2 * e), Paint()..color = const Color(0xFF3F6A8A))
        ..drawPath(vieleck([Offset(-1 * e, 1.8 * e), Offset(-0.6 * e, -2 * e), Offset(0.6 * e, -2 * e), Offset(1 * e, 1.8 * e)]), Paint()..color = const Color(0xFFF3ECDC))
        ..drawRect(Rect.fromLTRB(-0.8 * e, -0.6 * e, 0.8 * e, 0.4 * e), Paint()..color = const Color(0xFFB8503C))
        ..drawPath(vieleck([Offset(0.4 * e, -2.4 * e), Offset(4 * e, -3 * e), Offset(4 * e, -1.4 * e)]), Paint()..color = const Color(0xB3FFE08A))
        ..drawCircle(Offset(0, -2.4 * e), 0.6 * e, Paint()..color = const Color(0xFFFFE08A));
    });
    kleber(Offset(g.width * 0.8, g.height * 0.76), 0.2, 8 * e, 8 * e, const Color(0xFFE6B65A), () {
      // Eine Lokomotive.
      final d = Paint()..color = const Color(0xFF3A2A22);
      c
        ..drawRect(Rect.fromLTRB(-2.8 * e, -0.8 * e, 1.6 * e, 1.2 * e), d)
        ..drawRect(Rect.fromLTRB(0.6 * e, -2.4 * e, 2.8 * e, 1.2 * e), d)
        ..drawRect(Rect.fromLTRB(-2.2 * e, -2.2 * e, -1.4 * e, -0.6 * e), d);
      for (final x in const [-1.9, 0.0, 1.9]) {
        c.drawCircle(Offset(x * e, 1.6 * e), 0.8 * e, d);
      }
    });
    c.restore();
    for (final x in [g.width * 0.3, g.width * 0.7]) {
      final riemen = eckPfad(Offset(x, g.height / 2), 2.6, g.height - 0.2, 0.3);
      st.koerper(riemen, ton(_leder, -0.36), h: 0.5, glanz: 0.3, kante: 0.2);
      _naht(c, eckPfad(Offset(x, g.height / 2), 1.9, g.height - 1, 0.2), const Color(0x99EBCF9A), b: 0.16);
      final o = Offset(x, g.height * 0.86);
      st
        ..linie(eckPfad(o, 3.8, 3, 0.5), messing, 0.7)
        ..strang(Path()..moveTo(x, o.dy - 1.5)..lineTo(x, o.dy + 1.4), messing, 0.5, h: 0.2);
    }
    for (final o in [r.topLeft, r.topRight, r.bottomLeft, r.bottomRight]) {
      final v = Offset(o.dx < g.width / 2 ? 1 : -1, o.dy < g.height / 2 ? 1 : -1);
      st.metall(
        Path()
          ..moveTo(o.dx, o.dy + v.dy * 1)
          ..quadraticBezierTo(o.dx, o.dy, o.dx + v.dx * 1, o.dy)
          ..lineTo(o.dx + v.dx * 4.6, o.dy)
          ..quadraticBezierTo(o.dx + v.dx * 3.8, o.dy + v.dy * 3.8, o.dx, o.dy + v.dy * 4.6)
          ..close(),
        messing,
        h: 0.3,
      );
    }
    if (zettel.isNotEmpty) {
      final b = math.min(g.width * 0.34, zettel.length * 2.0 + 5), o = r.center;
      st
        ..koerper(eckPfad(o, b + 1.6, 7.4, 0.8), ton(_leder, -0.42), h: 0.5, kante: 0.25)
        ..papier(eckPfad(o, b, 5.8, 0.4), const Color(0xFFF1E6C8), h: 0.1, fasern: 10);
      maleText(c, zettel, o, 3.1, const Color(0xFF2E3850), breite: b - 1, schrift: MSchriftFamilie.papierHand);
    }
  }

  void ding(Canvas c, int i, Offset o, double k, double w, {double hebt = 0}) {
    final b = bilder[i];
    final (bx, hy) = s.dinge[i].form.mass(0);
    final f = k / (p.k * dichte);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(1 + hebt * 0.04);
    if (hebt > 0) {
      // Was man hochhebt, wirft einen weichen Schatten.
      c
        ..save()
        ..translate(hebt * 1.1, hebt * 1.9)
        ..rotate(w);
      for (final q in s.dinge[i].form.lagen[0]) {
        c.drawRect(Rect.fromLTWH((q.x - bx / 2) * k, (q.y - hy / 2) * k, k, k).deflate(k * 0.06), Paint()..color = Color.fromRGBO(5, 8, 10, 0.2 * hebt)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.9));
      }
      c.restore();
    }
    c
      ..rotate(w)
      ..scale(f)
      ..drawImage(b, Offset(-(bx * 5 + 1.4), -(hy * 5 + 1.2)) * (p.k / 10 * dichte), Paint()..filterQuality = FilterQuality.medium)
      ..restore();
  }

  /// Die Felder, die ein Ding an dieser Stelle belegt.
  Path felder(Packding d, Packlage l, {double eng = 0}) {
    final r = Path();
    for (final f in d.form.lagen[l.dreh]) {
      r.addRect(Rect.fromLTWH(p.kasten.left + (l.x + f.x) * p.k, p.kasten.top + (l.y + f.y) * p.k, p.k, p.k).deflate(eng));
    }
    return r;
  }

  /// Der Rand um alle Felder, ohne die Linien dazwischen.
  void rand(Canvas c, Packding d, Packlage l, Color f, double b) {
    final felder = d.form.lagen[l.dreh].toSet(), o = p.kasten.topLeft, k = p.k, z = _z(f, b);
    for (final q in felder) {
      final a = o + Offset((l.x + q.x) * k, (l.y + q.y) * k);
      for (final (dx, dy, von, bis) in [(0, -1, Offset.zero, Offset(k, 0)), (0, 1, Offset(0, k), Offset(k, k)), (-1, 0, Offset.zero, Offset(0, k)), (1, 0, Offset(k, 0), Offset(k, k))]) {
        if (!felder.contains(math.Point(q.x + dx, q.y + dy))) c.drawLine(a + von, a + bis, z);
      }
    }
  }

  void deckel(Canvas c, double w) {
    final m = p.deckel(w), a = p.aussen, aussenSicht = _y(m, a.height) > _y(m, 0);
    if (aussenSicht && w < 1.2) {
      c.drawPath(
        eckPfad(a.center + Offset(0.8 + w * 4, 1.4 + w * 7), a.width, a.height, 2),
        Paint()
          ..color = Color.fromRGBO(6, 6, 8, 0.5 - w * 0.2)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, 0.8 + w * 3),
      );
    }
    final b = aussenSicht ? aussen : innen;
    c
      ..save()
      ..transform(m.storage)
      ..drawImageRect(b, Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble()), Offset.zero & a.size, Paint()..filterQuality = FilterQuality.medium)
      ..drawRect(Offset.zero & a.size, Paint()..color = Color.fromRGBO(10, 6, 4, aussenSicht ? 0.12 * (w / 1.5).clamp(0, 1) : 0.16))
      ..restore();
  }

  double _y(Matrix4 m, double v) => (m.entry(1, 1) * v + m.entry(1, 3)) / (m.entry(3, 1) * v + 1);

  /// Die Schnallen schnappen über den Deckel, [t] von null bis eins.
  void schnallen(Canvas c, double t) {
    final st = Stift(c, 3), a = p.aussen;
    for (final (i, v) in const [-1.0, 1.0].indexed) {
      final q = ((t * 2 - i) * 1.0).clamp(0.0, 1.0);
      if (q <= 0) continue;
      final o = Offset(a.center.dx + v * a.width * 0.33, a.bottom), h = 4.4 * Curves.easeOutBack.transform(q);
      st
        ..metall(eckPfad(o.translate(0, -h / 2 + 0.6), 3.2, math.max(0.6, h), 0.5), messing, h: 0.5)
        ..kreis(o.translate(0, 0.4 - h * 0.5), 0.5, const Color(0xFF3A2A14));
    }
  }
}
