import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../stil/schriften.dart';
import '../entlasten_spiel.dart';
import '../handgriff.dart';
import 'fundstuecke.dart';
import 'geraet.dart' show maleText;
import 'stift.dart';

/// Die Serviette auf der Theke: oben oder links die gemalte Waage, darunter oder daneben, was man in die Hand nehmen kann, am Ende der Name.
class Waagenplan {
  Waagenplan(Rect frei, this.g, this.s) : hoch = g.height > g.width * 0.9 {
    if (hoch) {
      blatt = Rect.fromLTRB(1.3, frei.top + 0.3, g.width - 1.3, g.height * 0.795);
      final h = blatt.height;
      waage = Rect.fromLTRB(blatt.left + 1.2, blatt.top + 1, blatt.right - 1.2, blatt.top + h * 0.565);
      feld = Rect.fromLTRB(blatt.left + 1.6, waage.bottom + 1.6, blatt.right - 1.6, blatt.bottom - 1.4);
    } else {
      blatt = Rect.fromLTRB(1.8, math.max(10.6, frei.top), g.width - 10.8, g.height * 0.815);
      waage = Rect.fromLTRB(blatt.left + 1.4, blatt.top + 0.8, blatt.left + blatt.width * 0.54, blatt.bottom - 1.2);
      feld = Rect.fromLTRB(waage.right + 2, blatt.top + 1.4, blatt.right - 1.6, blatt.bottom - 1.4);
    }
    boden = waage.bottom;
    arm = waage.width * 0.29;
    breitL = waage.width * 0.4;
    breitR = waage.width * 0.33;
    hub = math.min(waage.height * 0.15, arm * 0.42);
    achse = Offset(waage.left + breitL / 2 + 0.6 + arm, waage.top + hub + 2.2);
    seil = boden - 1.4 - achse.dy - hub;
    // Fünf Gewichte liegen in zwei Reihen.
    final spalten = math.min(3, s.lasten.length), reihen = (s.lasten.length / 3).ceil();
    stueck = Size(math.min(8.6, (breitL - 0.4) / spalten), math.min(9.4, (seil * 0.86) / reihen));
    final n = s.gegen.length, sp = hoch ? (n <= 3 ? n : (n <= 8 ? (n / 2).ceil() : 4)) : (n <= 2 ? n : (n <= 4 ? 2 : (n <= 6 ? 3 : 4))), re = (n / sp).ceil(), w = math.min(feld.width / sp, 18.0), h = math.min(feld.height / re, 17.0);
    final oben = feld.center.dy - re * h / 2;
    for (var i = 0; i < n; i++) {
      final z = i ~/ sp, da = math.min(sp, n - z * sp);
      zellen.add(Rect.fromLTWH(feld.center.dx - da * w / 2 + (i % sp) * w, oben + z * h, w, h));
    }
    final nh = math.min(11.0, feld.height * 0.3), b = math.min(feld.width - 2, s.name.length * 0.5 * nh * 0.68 + 7), m = feld.top + feld.height * (hoch ? 0.24 : 0.22);
    name = Rect.fromCenter(center: Offset(feld.center.dx, m), width: b, height: nh);
  }

  static const teil = 0.62;

  final Size g;
  final EntlastenSpiel s;
  final bool hoch;
  late final Rect blatt, waage, feld, name;
  late final double boden, arm, breitL, breitR, hub, seil;
  late final Offset achse;

  /// So groß ist ein Gewicht mit dem, was darauf liegt.
  late final Size stueck;
  final zellen = <Rect>[];

  double get winkel => math.asin(hub / arm) * s.winkel;
  Offset ende({required bool links}) => achse + Offset.fromDirection(links ? math.pi - winkel : -winkel, arm);

  /// Die Mitte einer Schale. Sie pendelt ein wenig nach.
  Offset schale({required bool links}) => ende(links: links) + Offset((links ? 0.22 : -0.22) * s.schwung.clamp(-3.0, 3.0), seil);

  /// Wo ein Verdacht auf der Schale steht, von ihrer Mitte aus gemessen (Mitte unten). Was darüber lag, rutscht nach.
  Offset liegt(Verdachtslast l) {
    final da = [for (final x in s.lasten) if (!x.weg || x == l) x], i = da.indexOf(l), reihe = i ~/ 3, n = math.min(3, da.length - reihe * 3);
    return Offset((i % 3 - (n - 1) / 2) * stueck.width, -0.4 - reihe * stueck.height);
  }

  Rect kasten(Verdachtslast l, Offset versatz) => Rect.fromLTWH(versatz.dx - stueck.width / 2, versatz.dy - stueck.height, stueck.width, stueck.height);

  /// Wie viel Platz das Ding über seinem Gewicht hat.
  double get block => math.min(2.7, stueck.height * 0.32);

  double massstab(String was, double b, double h) {
    final f = fundstuecke[was];
    return f == null ? 0.5 : math.min(1.3, math.min(b / f.breite, h / f.hoehe));
  }
}

class Waagenmaler {
  Waagenmaler(this.p, this.s, {required this.dichte}) {
    grund = rastere(p.g * dichte, (c) {
      c.scale(dichte);
      palazzo ? _pult(c) : _theke(c);
      _serviette(c);
    });
    for (final w in {for (final l in s.lasten) l.was, for (final g in s.gegen) g.was}) {
      final f = fundstuecke[w] ?? fundstuecke['knopf']!, k = dichte * 1.1;
      dinge[w] = rastere(Size(f.breite + 4, f.hoehe + 4) * k, (c) {
        c
          ..scale(k)
          ..translate(f.breite / 2 + 2, f.hoehe / 2 + 2);
        maleFundstueck(c, w, 31);
      });
    }
  }

  final Waagenplan p;
  final EntlastenSpiel s;
  final double dichte;
  late final ui.Image grund;
  final dinge = <String, ui.Image>{};

  /// Früher schrieb man mit Feder und Tinte, und statt des Ballons kommt eine Taube.
  late final bool palazzo = s.szene.text('stil') == 'palazzo';
  late final Color kuli = palazzo ? const Color(0xFF4B2E63) : const Color(0xFF2C4A9A), blass = palazzo ? const Color(0xFFA693B4) : const Color(0xFF8FA0CC), hell = palazzo ? const Color(0xFFE6DCEB) : const Color(0xFFDDE4F4), rot = palazzo ? const Color(0xFFA8342F) : const Color(0xFFD9602A);

  void dispose() {
    grund.dispose();
    for (final b in dinge.values) {
      b.dispose();
    }
  }

  // ---------------------------------------------------------------- Untergrund

  void _theke(Canvas c) {
    final r = Offset.zero & p.g, s = Stift(c, 81), z = s.z;
    c.drawRect(r, Paint()..shader = ui.Gradient.linear(r.topLeft, r.bottomRight, const [Color(0xFF2F7F80), Color(0xFF236668), Color(0xFF184C50)], const [0, 0.5, 1]));
    // Bumerangs, wie auf jeder Theke, an der man nachts sitzt.
    for (var i = 0; i < 46; i++) {
      final o = Offset(z.zwischen(0, r.width), z.zwischen(0, r.height)), w = z.zwischen(0, math.pi * 2), k = z.zwischen(1.2, 2);
      Offset q(double x, double y) => o + Offset(x * math.cos(w) - y * math.sin(w), x * math.sin(w) + y * math.cos(w)) * k;
      s.linie(
        Path()
          ..moveTo(q(-1.3, 0.5).dx, q(-1.3, 0.5).dy)
          ..quadraticBezierTo(q(0, -1.1).dx, q(0, -1.1).dy, q(1.3, 0.5).dx, q(1.3, 0.5).dy),
        i % 3 == 0 ? const Color(0x4DF4D58A) : (i % 3 == 1 ? const Color(0x40E9A08C) : const Color(0x33DFF3EE)),
        0.42 * k / 1.6,
      );
    }
    s.c.drawRect(r, Paint()..shader = ui.Gradient.radial(Offset(r.width * 0.4, r.height * 0.4), r.longestSide * 0.7, const [Color(0x00000000), Color(0x66000A10)], const [0.4, 1]));
  }

  /// Ein Schreibpult aus Nussbaum bei Kerzenlicht, mit Feder und Tintenfass.
  void _pult(Canvas c) {
    final r = Offset.zero & p.g, s = Stift(c, 81), z = s.z;
    s.koerper(Path()..addRect(r.inflate(2)), const Color(0xFF5E3A26), h: 0, glanz: 0.12, tief: 0.3);
    for (var i = 0; i < 70; i++) {
      final y = z.zwischen(0, r.height), x = z.zwischen(-10, r.width), w = z.zwischen(12, 40);
      s.linie(Path()..moveTo(x, y)..cubicTo(x + w * 0.3, y + z.zwischen(-0.8, 0.8), x + w * 0.7, y + z.zwischen(-0.8, 0.8), x + w, y), i.isEven ? const Color(0x33280F06) : const Color(0x22D9A874), z.zwischen(0.12, 0.34));
    }
    s.c.drawRect(r, Paint()..shader = ui.Gradient.radial(Offset(r.width * 0.42, r.height * 0.3), r.longestSide * 0.75, const [Color(0x33FFC46A), Color(0x00000000), Color(0x99100602)], const [0, 0.45, 1]));
  }

  /// Die Rückseite eines Gedichts: Büttenpapier, und vorn schimmert es durch.
  void _gedicht(Canvas c) {
    final r = p.blatt, s = Stift(c, 82), z = s.z, rand = Path()..moveTo(r.left, r.top);
    for (final (a, b) in [(r.topLeft, r.topRight), (r.topRight, r.bottomRight), (r.bottomRight, r.bottomLeft), (r.bottomLeft, r.topLeft)]) {
      final n = ((b - a).distance / 1.6).ceil(), q = Offset(-(b - a).dy, (b - a).dx) / (b - a).distance;
      for (var i = 1; i <= n; i++) {
        final o = Offset.lerp(a, b, i / n)! + q * (i == n ? 0 : z.zwischen(-0.16, 0.24));
        rand.lineTo(o.dx, o.dy);
      }
    }
    s.papier(rand..close(), const Color(0xFFF3E8CE), h: 1, fasern: 90);
    c
      ..save()
      ..clipPath(rand);
    for (var y = r.top + 4.0; y < r.bottom - 3; y += 3.1) {
      if ((y ~/ 3.1) % 5 == 4) continue;
      final w = Path()..moveTo(r.right - 5, y), bis = r.left + 5 + z.zwischen(0, r.width * 0.3);
      for (var x = r.right - 5; x > bis; x -= 0.9) {
        w.quadraticBezierTo(x - 0.3, y + z.zwischen(-1, 0.4), x - 0.9, y + z.zwischen(-0.2, 0.2));
      }
      s.linie(w, const Color(0x10503020), 0.34);
    }
    // Ein Klecks, und die Feder, von der er stammt.
    final o = Offset(r.right - 4.4, r.top + 3.6);
    s.kreis(o, 0.9, kuli.withValues(alpha: 0.85));
    for (var i = 0; i < 9; i++) {
      final a = z.zwischen(0, math.pi * 2), d = z.zwischen(1, 2.6);
      s.kreis(o + Offset.fromDirection(a, d), z.zwischen(0.08, 0.3), kuli.withValues(alpha: 0.7));
    }
    c.restore();
    _boden(s, c);
  }

  /// Eine Taube fliegt auf der Stelle, der Faden hängt in ihrem Schnabel.
  void _taube(Stift st, Offset m, double k, double deckt, double t, int nr) {
    final c = st.c, w = Color.lerp(const Color(0xFFF6F1E6), const Color(0xFFB9B4C4), (nr % 3) / 2)!.withValues(alpha: deckt), schlag = math.sin(t * 17 + nr * 2), tinte = kuli.withValues(alpha: deckt), nach = nr.isEven ? 1.0 : -1.0;
    void fl(Path q, Color f) {
      c.drawPath(q, Paint()..color = f);
      st.linie(q, tinte, 0.2);
    }

    c
      ..save()
      ..translate(m.dx, m.dy)
      ..scale(k * nach, k);
    fl(Path()..moveTo(0.3, -0.4)..quadraticBezierTo(-0.4, -2 - 1.5 * schlag, -2.4, -2.2 - 2.2 * schlag)..quadraticBezierTo(-2, -0.4, -0.9, 0.2)..close(), Color.lerp(w, tinte, 0.16)!);
    fl(Path()..moveTo(-1.6, 0.1)..lineTo(-3.4, -0.2)..lineTo(-3.5, 0.9)..lineTo(-1.5, 0.8)..close(), w);
    fl(Path()..moveTo(1.4, -0.9)..cubicTo(1, 0.4, 0.4, 1.3, -0.6, 1.2)..cubicTo(-1.6, 1.1, -2.1, 0.7, -1.9, 0.2)..cubicTo(-1.2, -0.7, 0, -0.5, 0.7, -1.1)..close(), w);
    fl(kreisPfad(const Offset(1.3, -1.3), 0.72), w);
    fl(vieleck(const [Offset(1.9, -1.4), Offset(2.6, -1.05), Offset(1.85, -0.95)]), const Color(0xFFE0A050).withValues(alpha: deckt));
    st.kreis(const Offset(1.45, -1.45), 0.14, tinte);
    fl(Path()..moveTo(0.5, -0.2)..quadraticBezierTo(0.4, -2.2 - 1.8 * schlag, -1.2, -3 - 2.4 * schlag)..quadraticBezierTo(-1.6, -0.9, -0.8, 0.3)..close(), w);
    c.restore();
  }

  void _serviette(Canvas c) {
    if (palazzo) return _gedicht(c);
    final r = p.blatt, s = Stift(c, 82);
    s.papier(Path()..addRRect(RRect.fromRectAndRadius(r, const Radius.circular(0.5))), const Color(0xFFF7F4EC), h: 1, fasern: 60);
    // Der geprägte Rand: lauter kleine Punkte in zwei Reihen.
    for (final d in const [0.7, 1.4]) {
      final q = r.deflate(d);
      for (var x = q.left; x < q.right; x += 0.9) {
        for (final y in [q.top, q.bottom]) {
          s
            ..kreis(Offset(x, y), 0.17, const Color(0x24000000))
            ..kreis(Offset(x - 0.07, y - 0.07), 0.12, const Color(0xCCFFFFFF));
        }
      }
      for (var y = q.top + 0.9; y < q.bottom; y += 0.9) {
        for (final x in [q.left, q.right]) {
          s
            ..kreis(Offset(x, y), 0.17, const Color(0x24000000))
            ..kreis(Offset(x - 0.07, y - 0.07), 0.12, const Color(0xCCFFFFFF));
        }
      }
    }
    // Zweimal gefaltet.
    final m = r.center;
    s
      ..strich(Offset(m.dx, r.top), Offset(m.dx, r.bottom), const Color(0x14000000), 0.3)
      ..strich(Offset(m.dx + 0.28, r.top), Offset(m.dx + 0.28, r.bottom), const Color(0x99FFFFFF), 0.2)
      ..strich(Offset(r.left, m.dy), Offset(r.right, m.dy), const Color(0x14000000), 0.3)
      ..strich(Offset(r.left, m.dy + 0.28), Offset(r.right, m.dy + 0.28), const Color(0x99FFFFFF), 0.2);
    // Der Rand einer Tasse.
    final o = Offset(r.right - 4, p.hoch ? p.waage.bottom + 1 : r.top + 4);
    c
      ..save()
      ..clipRect(r);
    s
      ..linie(Path()..addArc(Rect.fromCircle(center: o, radius: 6), 0.4, 4.8), const Color(0x38A8703A), 0.5)
      ..linie(Path()..addArc(Rect.fromCircle(center: o, radius: 5.6), 1, 2.6), const Color(0x26A8703A), 0.3);
    c.restore();
    _boden(s, c);
  }

  /// Der Strich, auf dem alles steht, Säule und Fuß.
  void _boden(Stift s, Canvas c) {
    _kuli(s, Path()..moveTo(p.waage.left + 0.6, p.boden + 0.1)..quadraticBezierTo(p.waage.center.dx, p.boden + 0.5, p.waage.right - 0.6, p.boden), 0.26);
    for (var i = 0; i < 12; i++) {
      final x = p.waage.left + 2 + i * (p.waage.width - 4) / 11;
      s.strich(Offset(x, p.boden + 0.4), Offset(x - 0.9, p.boden + 1.2), blass, 0.14);
    }
    final a = p.achse;
    _kuli(
      s,
      Path()
        ..moveTo(a.dx - 0.55, a.dy + 1)
        ..lineTo(a.dx - 0.75, p.boden - 2.6)
        ..quadraticBezierTo(a.dx - 1.4, p.boden - 1.4, a.dx - 4.4, p.boden - 0.9)
        ..lineTo(a.dx - 4.6, p.boden)
        ..moveTo(a.dx + 0.55, a.dy + 1)
        ..lineTo(a.dx + 0.75, p.boden - 2.6)
        ..quadraticBezierTo(a.dx + 1.4, p.boden - 1.4, a.dx + 4.4, p.boden - 0.9)
        ..lineTo(a.dx + 4.6, p.boden),
      0.28,
    );
    for (var y = a.dy + 2; y < p.boden - 3; y += 1.1) {
      s.strich(Offset(a.dx - 0.4, y), Offset(a.dx + 0.4, y - 0.7), blass, 0.12);
    }
  }

  /// Ein Strich mit dem Kugelschreiber: zweimal gezogen, weil man nachdenkt.
  void _kuli(Stift s, Path p, double b, [Color? farbe]) {
    final f = farbe ?? kuli;
    s
      ..linie(p, f, b)
      ..linie(p.shift(const Offset(0.14, 0.1)), f.withValues(alpha: 0.45 * f.a), b * 0.6);
  }

  // ------------------------------------------------------------------- Waage

  void waage(Canvas c, double t) {
    final s = Stift(c, 83), l = p.ende(links: true), r = p.ende(links: false), a = p.achse;
    void schale(Offset e, Offset m, double b) {
      s
        ..strich(e, m + Offset(-b / 2, 0), kuli, 0.17)
        ..strich(e, m + Offset(b / 2, 0), kuli, 0.17)
        ..strich(e, m + Offset(b * 0.1, 0), blass, 0.12);
      final p = Path()
        ..moveTo(m.dx - b / 2 - 0.5, m.dy)
        ..lineTo(m.dx + b / 2 + 0.5, m.dy)
        ..quadraticBezierTo(m.dx + b * 0.3, m.dy + 1.5, m.dx, m.dy + 1.5)
        ..quadraticBezierTo(m.dx - b * 0.3, m.dy + 1.5, m.dx - b / 2 - 0.5, m.dy)
        ..close();
      c.drawPath(p, Paint()..color = hell);
      _kuli(s, p, 0.24);
    }

    schale(l, p.schale(links: true), p.breitL);
    schale(r, p.schale(links: false), p.breitR);
    // Der Balken, in der Mitte dicker.
    final q = Offset.fromDirection(-p.winkel + math.pi / 2, 0.75), balken = Path()
      ..moveTo(l.dx, l.dy)
      ..quadraticBezierTo((a - q).dx, (a - q * 2).dy, r.dx, r.dy)
      ..quadraticBezierTo((a + q).dx, (a + q * 2).dy, l.dx, l.dy)
      ..close();
    c.drawPath(balken, Paint()..color = hell);
    _kuli(s, balken, 0.28);
    for (final e in [l, r]) {
      s
        ..kreis(e, 0.5, const Color(0xFFF7F4EC))
        ..linie(kreisPfad(e, 0.5), kuli, 0.2);
    }
    s
      ..kreis(a, 1, const Color(0xFFF7F4EC))
      ..linie(kreisPfad(a, 1), kuli, 0.26)
      ..kreis(a, 0.3, kuli);
    // Die Zunge zeigt, wie es steht.
    final z = Offset.fromDirection(-p.winkel - math.pi / 2, 2.6);
    _kuli(s, Path()..moveTo(a.dx, a.dy)..lineTo((a + z).dx, (a + z).dy), 0.24);
  }

  void ding(Canvas c, String was, Offset o, double k, {double dreh = 0, double deckt = 1, double hebt = 0}) {
    final f = fundstuecke[was] ?? fundstuecke['knopf']!, b = dinge[was]!;
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(dreh)
      ..scale(k * (1 + 0.12 * hebt))
      ..drawImageRect(
        b,
        Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble()),
        Rect.fromCenter(center: Offset.zero, width: f.breite + 4, height: f.hoehe + 4),
        Paint()
          ..filterQuality = FilterQuality.medium
          ..color = Color.fromRGBO(255, 255, 255, deckt.clamp(0.0, 1.0)),
      )
      ..restore();
  }

  /// Ein Verdacht auf seinem Gewicht. [lang] ist, wie viel es noch wiegt: Bei null ist es nur noch Papier.
  void last(Canvas c, Verdachtslast l, Offset unten, double t, {double leuchtet = 0}) {
    final st = p.stueck, bl = p.block, s = Stift(c, 84 + l.nr), weg = l.weg ? l.seitWeg : 0.0;
    var o = unten, deckt = 1.0;
    if (l.weg) {
      // Ein Ballon kommt und nimmt ihn mit.
      final auf = math.max(0.0, weg - 0.45);
      o += Offset(1.3 * math.sin(auf * 2.4 + l.nr), -7 * auf * auf - 1.5 * auf);
      deckt = (2.3 - weg).clamp(0.0, 1.0);
      if (deckt <= 0) return;
    }
    final n = l.seitNein < 0.6 ? 0.7 * math.sin(l.seitNein * 38) * (1 - l.seitNein / 0.6) : 0.0;
    o += Offset(n, 0);
    final b = Rect.fromLTRB(o.dx - st.width / 2 + 0.25, o.dy - bl, o.dx + st.width / 2 - 0.25, o.dy), rund = RRect.fromRectAndRadius(b, const Radius.circular(0.7));
    final mitte = Offset(o.dx, o.dy - bl - (st.height - bl) / 2 + 0.2), k = p.massstab(l.was, st.width - 1, st.height - bl - 0.4);
    if (l.weg) {
      final da = Curves.easeOutBack.transform((weg / 0.45).clamp(0.0, 1.0)), m = mitte - Offset(0, st.height * 0.5 + 3.2 * da), r = 2.5 * da, f = const [Color(0xFFF2B65A), Color(0xFF8CC7C0), Color(0xFFE79A8E), Color(0xFFA9B8E8), Color(0xFFB9D08A)][l.nr % 5];
      if (palazzo) {
        final o = m + Offset(l.nr.isEven ? 1.9 : -1.9, -0.8) * da;
        s.linie(Path()..moveTo(o.dx, o.dy)..quadraticBezierTo(o.dx, mitte.dy - 1.6, mitte.dx, mitte.dy), kuli.withValues(alpha: deckt), 0.16);
        _taube(s, m, 1.15 * da, deckt, t, l.nr);
      } else {
        s.strich(m + Offset(0, r), mitte, kuli.withValues(alpha: deckt), 0.16);
        c.drawOval(Rect.fromCenter(center: m, width: r * 1.8, height: r * 2.1), Paint()..color = f.withValues(alpha: 0.9 * deckt));
        s
          ..linie(ovalPfad(m, r * 1.8, r * 2.1), kuli.withValues(alpha: deckt), 0.22)
          ..linie(Path()..addArc(Rect.fromCenter(center: m, width: r * 1.1, height: r * 1.4), 3.4, 1), const Color(0xFFFFFFFF).withValues(alpha: 0.9 * deckt), 0.3);
      }
    }
    if (leuchtet > 0.01) {
      c.drawRRect(
        RRect.fromRectAndRadius(p.kasten(l, o).inflate(0.2), const Radius.circular(1)),
        Paint()..color = const Color(0xFFFFD27A).withValues(alpha: 0.55 * leuchtet),
      );
    }
    if (!l.weg) {
      c
        ..drawRRect(rund.shift(const Offset(0.2, 0.25)), Paint()..color = const Color(0x40000000))
        ..drawRRect(rund, Paint()..shader = ui.Gradient.linear(b.topLeft, b.bottomRight, const [Color(0xFF5B6170), Color(0xFF3A3F4C), Color(0xFF262A34)], const [0, 0.5, 1]));
      s.strich(Offset(b.left + 0.6, b.top + 0.3), Offset(b.right - 0.6, b.top + 0.3), const Color(0x66FFFFFF), 0.14);
    } else {
      // Nur noch die Umrisse eines Gewichts.
      c.drawRRect(rund, Paint()..color = (palazzo ? const Color(0xFFF3E8CE) : const Color(0xFFF7F4EC)).withValues(alpha: deckt));
      s.linie(Path()..addRRect(rund), blass.withValues(alpha: deckt), 0.18);
    }
    final h = math.min(bl * 0.68, (b.width - 0.6) / (l.name.length * 0.5));
    maleText(c, l.name, b.center, h, l.weg ? kuli.withValues(alpha: deckt) : const Color(0xFFF4EFE0), schrift: MSchriftFamilie.ui, dick: FontWeight.w700, zeilen: 1);
    ding(c, l.was, mitte, k, deckt: deckt);
  }

  void gegen(Canvas c, Entlastung g, Offset o, {double hebt = 0, double deckt = 1, bool traegt = false}) {
    final r = p.zellen[g.nr], name = 2.0, k = p.massstab(g.was, r.width - 2.2, r.height - name * 1.5 - 1.6) * (1 - (traegt ? 0.42 : 0) * hebt);
    if (hebt > 0.02 && !traegt) c.drawRRect(RRect.fromRectAndRadius(r.deflate(0.4), const Radius.circular(1.2)), Paint()..color = const Color(0xFFFFD27A).withValues(alpha: 0.45 * hebt * deckt));
    ding(c, g.was, o - Offset(0, traegt ? 0 : name * 0.75), k, hebt: hebt, deckt: deckt * (g.gewogen && g.nett && !traegt ? 0.45 : 1), dreh: 0.06 * math.sin(g.nr * 2.3 + 1));
    if (!traegt) maleText(c, g.name, Offset(r.center.dx, r.bottom - name * 0.9), math.min(name, (r.width - 0.8) / (g.name.length * 0.44)), kuli.withValues(alpha: deckt * (g.gewogen && g.nett ? 0.5 : 1)), schrift: MSchriftFamilie.papierHand, dick: FontWeight.w700, zeilen: 1);
  }

  // -------------------------------------------------------------------- Name

  void name(Canvas c, double da, double t, {required bool wartet}) {
    if (da < 0.01) return;
    final r = p.name, h = math.min(r.height * 0.68, (r.width - 6) / (s.name.length * 0.46)), st = Stift(c, 90);
    maleText(c, s.name, r.center, h, kuli.withValues(alpha: da), schrift: MSchriftFamilie.papierHand, dick: FontWeight.w700, zeilen: 1);
    if (wartet) {
      // Hier geht der Strich entlang.
      final p = 0.5 + 0.5 * math.sin(t * 4);
      for (var x = r.left + 1; x < r.right - 1; x += 2) {
        st.strich(Offset(x, r.center.dy), Offset(x + 1, r.center.dy), const Color(0xFFD9772A).withValues(alpha: da * (0.25 + 0.35 * p)), 0.3);
      }
    }
    if (s.strichBis > s.strichVon) {
      final von = r.left + r.width * s.strichVon, bis = r.left + r.width * s.strichBis;
      for (final (dy, b) in const [(0.0, 0.75), (0.55, 0.45)]) {
        final w = Path()..moveTo(von, r.center.dy + dy);
        for (var x = von; x < bis; x += 1) {
          w.lineTo(x, r.center.dy + dy + 0.28 * math.sin(x * 0.9 + dy * 4));
        }
        st.linie(w..lineTo(bis, r.center.dy + dy), rot, b);
      }
    }
  }

  /// Was übrig bleibt, Zeile für Zeile mit der Hand geschrieben.
  void rest(Canvas c) {
    if (!s.geschafft || s.rest.isEmpty) return;
    final r = p.name, oben = r.bottom + 0.6, breit = math.min(p.feld.width - 2, 36.0), links = p.feld.center.dx - breit / 2, h = math.min(5.0, (p.feld.bottom - oben) / s.rest.length), st = Stift(c, 91);
    for (final (i, z) in s.rest.indexed) {
      final v = (s.geschrieben - i).clamp(0.0, 1.0);
      if (v <= 0) break;
      final g = math.min(h * 0.62, (breit - 5) / (z.length * 0.44)), y = oben + i * h, x = links + 4;
      c
        ..save()
        ..clipRect(Rect.fromLTWH(links - 1, y - 1, (breit + 4) * v, h + 2));
      maleText(c, z, Offset(x, y), g, palazzo ? kuli : const Color(0xFF26324F), schrift: MSchriftFamilie.papierHand, dick: FontWeight.w700, mittig: false, zeilen: 1);
      st.kreis(Offset(links + 1.8, y + g * 0.7), 0.45, rot);
      c.restore();
    }
  }

  // ------------------------------------------------------------------- Figur

  /// Wer da oben hängt, mit dem Kugelschreiber gemalt. [angst] eins: festhalten. Null: Boden unter den Füßen.
  void figur(Canvas c, Offset fuss, double angst, double t) {
    final st = Stift(c, 95), k = math.min(p.breitR / 15, (p.seil - 4) / 13.5), wackelt = angst * 0.05 * math.sin(t * 9) + p.s.schwung * 0.05;
    c
      ..save()
      ..translate(fuss.dx, fuss.dy)
      ..rotate(-wackelt.clamp(-0.3, 0.3))
      ..scale(k);
    void fuellung(Path w, Color f) {
      c.drawPath(w, Paint()..color = f);
      _kuli(st, w, 0.26);
    }

    void li(List<Offset> o, [double b = 0.3]) => _kuli(st, Path()..addPolygon(o, false), b);
    void gesicht(Offset m, double r) {
      final d = angst > 0.5;
      for (final x in const [-0.38, 0.38]) {
        if (angst < 0.1) {
          st.linie(Path()..addArc(Rect.fromCircle(center: m + Offset(x * r, -0.05 * r), radius: 0.17 * r), math.pi, math.pi), kuli, 0.2);
        } else {
          st.kreis(m + Offset(x * r, -0.05 * r), 0.13 * r, kuli);
        }
        st.strich(m + Offset((x - 0.17) * r, (-0.38 - (x < 0 ? 0 : 0.16) * angst) * r), m + Offset((x + 0.17) * r, (-0.38 - (x < 0 ? 0.16 : 0) * angst) * r), kuli, 0.18);
      }
      if (d) {
        st.linie(ovalPfad(m + Offset(0, 0.48 * r), 0.42 * r, 0.36 * r), kuli, 0.2);
        // Ein Tropfen Angst.
        st.linie(Path()..moveTo(m.dx + r * 1.15, m.dy - r * 0.5)..quadraticBezierTo(m.dx + r * 1.42, m.dy - r * 0.05, m.dx + r * 1.15, m.dy - r * 0.02)..quadraticBezierTo(m.dx + r * 0.95, m.dy - r * 0.08, m.dx + r * 1.15, m.dy - r * 0.5), const Color(0xFF5E93B5), 0.2);
      } else {
        st.linie(Path()..addArc(Rect.fromCircle(center: m + Offset(0, 0.18 * r), radius: 0.42 * r), 0.4 + angst, math.pi - 0.8 - 2 * angst), kuli, 0.22);
      }
    }

    // Arme: in der Not nach oben an die Schnüre, sonst entspannt.
    Offset hand(double s) => Offset.lerp(Offset(3 * s, -3.2), Offset(4.3 * s, -8.6 + 0.3 * math.sin(t * 11 + s)), angst)!;
    switch (p.s.figur) {
      case 'katze':
        const f = Color(0xFF6B5A52);
        final sw = Path()..moveTo(2.4, -0.8)..cubicTo(6, -0.6, 5.4, -5 - 3 * angst, 3.8 + 0.5 * math.sin(t * 5), -4.2 - 4 * angst);
        _kuli(st, sw, 1.1, f);
        fuellung(Path()..moveTo(-2.9, 0)..cubicTo(-3.4, -4, -1.8, -6.6, 0, -6.6)..cubicTo(1.8, -6.6, 3.4, -4, 2.9, 0)..close(), ton(f, 0.25));
        fuellung(Path()..moveTo(-2.4, -9.4)..lineTo(-2.2, -11.6)..lineTo(-0.9, -10.5)..lineTo(0.9, -10.5)..lineTo(2.2, -11.6)..lineTo(2.4, -9.4)..quadraticBezierTo(2.4, -6.2, 0, -6.2)..quadraticBezierTo(-2.4, -6.2, -2.4, -9.4)..close(), ton(f, 0.25));
        for (final x in const [-1.0, 1.0]) {
          li([Offset(1.3 * x, -7.6), Offset(3.6 * x, -8 - angst)], 0.14);
          li([Offset(1.3 * x, -7.3), Offset(3.6 * x, -7.1)], 0.14);
          fuellung(ovalPfad(Offset(1.1 * x, -0.3), 1.7, 1.1), const Color(0xFFF1ECE2));
        }
        gesicht(const Offset(0, -8.4), 2.2);
      case 'hund':
        const f = Color(0xFFC79A62);
        _kuli(st, Path()..moveTo(2.6, -1.4)..quadraticBezierTo(4.6, -2, 4.6 + 0.8 * (1 - angst) * math.sin(t * 14), -4 + 3 * angst), 0.9, f);
        fuellung(Path()..moveTo(-2.9, 0)..cubicTo(-3.2, -4, -2, -6.4, 0, -6.4)..cubicTo(2, -6.4, 3.2, -4, 2.9, 0)..close(), ton(f, 0.3));
        fuellung(ovalPfad(const Offset(0, -8.4), 4.6, 4.8), ton(f, 0.3));
        for (final x in const [-1.0, 1.0]) {
          fuellung(Path()..moveTo(1.6 * x, -10.4)..quadraticBezierTo(4.2 * x, -10.4 - 2 * angst, 3.7 * x, -7 - 2 * angst)..quadraticBezierTo(2.6 * x, -7, 1.6 * x, -10.4)..close(), f);
          fuellung(ovalPfad(Offset(1.2 * x, -0.3), 1.8, 1.1), const Color(0xFFF1ECE2));
        }
        gesicht(const Offset(0, -8.5), 2.1);
        st.kreis(const Offset(0, -8.1), 0.42, kuli);
      case 'papagei':
        const f = Color(0xFF6DAA5E);
        for (final x in const [-1.0, 1.0]) {
          // In der Not schlägt er mit den Flügeln.
          final e = Offset(5.2 * x, -4 - 4.5 * angst + 1.6 * angst * math.sin(t * 16));
          fuellung(Path()..moveTo(1.6 * x, -6.4)..quadraticBezierTo(4 * x, -7 - 2 * angst, e.dx, e.dy)..quadraticBezierTo(3.4 * x, -2.4, 1.6 * x, -2.6)..close(), const Color(0xFF4F8AC0));
        }
        fuellung(Path()..moveTo(-1, -1)..lineTo(-0.7, 1.4)..lineTo(0.7, 1.4)..lineTo(1, -1)..close(), const Color(0xFFD97A4A));
        fuellung(Path()..moveTo(0, -10.8)..cubicTo(3, -10.6, 2.9, -7.4, 2.6, -4.6)..cubicTo(2.4, -1.8, 1.2, -0.6, 0, -0.6)..cubicTo(-1.2, -0.6, -2.4, -1.8, -2.6, -4.6)..cubicTo(-2.9, -7.4, -3, -10.6, 0, -10.8)..close(), ton(f, 0.15));
        for (final x in const [-0.6, 0.0, 0.6]) {
          li([Offset(x, -10.7), Offset(x * 2.6, -12.6 - 0.6 * angst)], 0.3);
        }
        gesicht(const Offset(0, -8.4), 1.9);
        fuellung(Path()..moveTo(-0.7, -8.2)..quadraticBezierTo(0, -9, 0.7, -8.2)..quadraticBezierTo(0.4, -6.8, 0, -6.6)..quadraticBezierTo(-0.4, -6.8, -0.7, -8.2)..close(), const Color(0xFFF2B65A));
      case 'dame':
        // Ein weiter Rock auf Reifen, das Haar aufgetürmt, und darin steckt eine Schreibfeder.
        const seide = Color(0xFF7FA08F), unter = Color(0xFFF2E3C4), haut = Color(0xFFF7E3D0), haar = Color(0xFF7A4A34);
        final weht = 0.5 * angst * math.sin(t * 7);
        for (final x in const [-1.0, 1.0]) {
          final strampelt = 0.7 * angst * math.sin(t * 9 + x);
          li([Offset(0.8 * x, -1.6), Offset((0.8 + 0.3 * angst) * x + strampelt * 0.4, -0.3)], 0.5);
          fuellung(Path()..moveTo(0.4 * x + strampelt * 0.4, -0.5)..lineTo(1.9 * x + strampelt * 0.4, 0)..lineTo(0.4 * x + strampelt * 0.4, 0.1)..close(), const Color(0xFFA8342F));
        }
        for (final x in const [-1.0, 1.0]) {
          final h = hand(x);
          _kuli(st, Path()..moveTo(1.3 * x, -7)..quadraticBezierTo((2.9 + 0.9 * angst) * x, -5.6 - angst, h.dx, h.dy), 0.55);
          // Spitzen am Ellenbogen.
          fuellung(ovalPfad(Offset.lerp(Offset(1.3 * x, -7), h, 0.55)! + Offset(0.7 * x, 0.5 * (1 - angst)), 1.5, 1), unter);
          fuellung(kreisPfad(h, 0.48), haut);
        }
        fuellung(Path()..moveTo(-1, -5.4)..cubicTo(-4.6, -5.4, -4.9 + weht, -3, -4.7 + weht, -1.2)..quadraticBezierTo(0, -0.3, 4.7 + weht, -1.2)..cubicTo(4.9 + weht, -3, 4.6, -5.4, 1, -5.4)..close(), seide);
        fuellung(Path()..moveTo(-0.3, -5.3)..quadraticBezierTo(-1.7, -3, -2 + weht, -0.95)..quadraticBezierTo(0, -0.7, 2 + weht, -0.95)..quadraticBezierTo(1.7, -3, 0.3, -5.3)..close(), unter);
        for (final (i, y) in const [-3.6, -2.3].indexed) {
          _kuli(st, Path()..moveTo(-0.9 - i * 0.5 + weht * 0.4, y)..quadraticBezierTo(0, y + 0.7, 0.9 + i * 0.5 + weht * 0.4, y), 0.16);
        }
        fuellung(Path()..moveTo(-1.5, -7.6)..quadraticBezierTo(0, -6.9, 1.5, -7.6)..lineTo(0.9, -5.2)..quadraticBezierTo(0, -4.7, -0.9, -5.2)..close(), seide);
        for (final y in const [-6.6, -5.9]) {
          fuellung(vieleck([Offset(0, y), Offset(-0.5, y - 0.3), Offset(-0.5, y + 0.3), Offset(0, y), Offset(0.5, y - 0.3), Offset(0.5, y + 0.3)]), const Color(0xFFA8342F));
        }
        // Die Feder zittert mit.
        c
          ..save()
          ..translate(1.1, -12)
          ..rotate(0.42 + 0.14 * angst * math.sin(t * 13));
        fuellung(Path()..moveTo(0, 0.6)..cubicTo(-1.1, -1.4, -0.8, -3.6, 0.3, -5)..cubicTo(1.1, -3.4, 1, -1.4, 0, 0.6)..close(), const Color(0xFFFBF7EC));
        li(const [Offset(0, 1), Offset(0.25, -4.4)], 0.16);
        c.restore();
        fuellung(Path()..moveTo(-2, -9.4)..cubicTo(-2.9, -11.4, -2, -13.6, 0, -13.6)..cubicTo(2, -13.6, 2.9, -11.4, 2, -9.4)..close(), haar);
        for (final x in const [-1.0, 1.0]) {
          fuellung(ovalPfad(Offset(2.1 * x, -8.9), 0.9, 1.3), haar);
        }
        fuellung(ovalPfad(const Offset(0, -9.5), 3.7, 4), haut);
        st.linie(Path()..addArc(Rect.fromCenter(center: const Offset(0, -12), width: 2.6, height: 1.6), math.pi + 0.3, math.pi - 0.6), ton(haar, 0.3), 0.2);
        gesicht(const Offset(0, -9.3), 1.75);
        for (final x in const [-1.0, 1.0]) {
          st.kreis(Offset(1.1 * x, -8.7), 0.34, const Color(0x66D97A6A));
        }
      case final wer:
        final frau = wer == 'frau', jacke = frau ? const Color(0xFFB98AB0) : const Color(0xFFD8BE8E);
        final knie = 0.7 * angst;
        for (final x in const [-1.0, 1.0]) {
          li([Offset(0.8 * x, -3.6), Offset((0.9 + knie) * x, -1.9), Offset(0.9 * x, -0.2)], 0.5);
          li([Offset(0.9 * x, -0.2), Offset(2 * x, -0.1)], 0.6);
          final h = hand(x);
          _kuli(st, Path()..moveTo(1.5 * x, -7)..quadraticBezierTo((2.9 + 0.9 * angst) * x, -5.6 - angst, h.dx, h.dy), 0.55);
          fuellung(kreisPfad(h, 0.5), const Color(0xFFF3D9C2));
        }
        fuellung(
          frau
              ? (Path()..moveTo(-1.3, -7.6)..lineTo(1.3, -7.6)..lineTo(3, -2.6)..quadraticBezierTo(0, -2, -3, -2.6)..close())
              : (Path()..moveTo(-1.8, -7.5)..quadraticBezierTo(0, -8, 1.8, -7.5)..lineTo(1.9, -3.2)..lineTo(-1.9, -3.2)..close()),
          jacke,
        );
        if (frau) {
          for (var x = -1.6; x <= 1.7; x += 0.8) {
            st.kreis(Offset(x, -3.6), 0.2, const Color(0xFFF7F4EC));
          }
          fuellung(kreisPfad(const Offset(0, -12.1), 1.1), const Color(0xFFCFCBD2));
        } else {
          final w = 0.8 * angst * math.sin(t * 7);
          fuellung(vieleck([const Offset(-0.35, -7.5), const Offset(0.35, -7.5), Offset(0.55 + w, -4.6), Offset(w, -4), Offset(-0.55 + w, -4.6)]), const Color(0xFFD9602A));
          // Sein Köfferchen lässt er nicht los.
          final h = hand(1);
          fuellung(eckPfad(h + const Offset(0.2, 1.5), 2.6, 1.9, 0.3), const Color(0xFF9A7048));
        }
        fuellung(kreisPfad(const Offset(0, -9.6), 2.05), const Color(0xFFF7E3D0));
        if (frau) {
          _kuli(st, Path()..addArc(Rect.fromCircle(center: const Offset(0, -9.6), radius: 2.05), math.pi + 0.2, math.pi - 0.4), 0.7, const Color(0xFFA9A4B0));
        } else {
          for (var i = 0; i < 5; i++) {
            li([Offset(-1.3 + i * 0.6, -11.3), Offset(-0.9 + i * 0.75, -11.9 - 0.7 * angst)], 0.24);
          }
        }
        gesicht(const Offset(0, -9.5), 1.9);
    }
    c.restore();
  }
}
