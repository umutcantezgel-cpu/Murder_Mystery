import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../game/scene/palette.dart' show parseHex;
import '../../stil/schriften.dart';
import '../stricken_spiel.dart';
import 'geraet.dart';
import 'stift.dart';

/// Links der Schal, rechts die Karte, darunter die Nadeln und ganz unten die Knäuel.
class Strickplan {
  Strickplan(Rect frei, this.g, this.stuecke, this.garne) : hoch = g.height > g.width * 0.9 {
    final Rect alles;
    if (hoch) {
      alles = Rect.fromLTRB(1.5, frei.top + 0.6, g.width - 1.5, g.height * 0.79);
      schal = Rect.fromLTRB(2.6, alles.top + 2.6, 18.6, alles.bottom);
      karte = Rect.fromLTRB(22.4, alles.top, alles.right, alles.top + 15.5);
      nadel = Offset((22 + alles.right) / 2 + 0.6, karte.bottom + 6.4);
      m = 1;
      radius = garne > 2 ? 5.1 : 6;
      for (var i = 0; i < garne; i++) {
        knaeuel.add(Offset(nadel.dx + (i - (garne - 1) / 2) * math.min(17.5, 34 / garne), alles.bottom - radius - 0.6));
      }
    } else {
      final rechts = g.width - (g.width > 118 ? 11 : 6);
      alles = Rect.fromLTRB(3, math.max(11.6, frei.top - 4), rechts, g.height - 4);
      schal = Rect.fromLTRB(5, alles.top + 2.4, 5 + g.width * 0.17, g.height * 0.78);
      final mitte = schal.right + 4.5, w = (rechts - mitte) * 0.4;
      karte = Rect.fromLTWH(mitte, alles.top, w, 16);
      nadel = Offset(karte.right + 3 + (rechts - karte.right - 3) / 2, alles.top + 3.6);
      m = math.min(1, g.height / 66);
      radius = 5.2;
      for (var i = 0; i < garne; i++) {
        knaeuel.add(Offset(nadel.dx + (i - (garne - 1) / 2) * (garne > 2 ? 13 : 15.5), alles.bottom - radius));
      }
    }
    final roh = [for (final s in stuecke) muster(s).fold(0.0, (h, r) => h + reihenhoehe(_mittel(r)))], summe = roh.fold(0.0, (a, b) => a + b);
    faktor = schal.height / summe;
    // Das älteste Stück hängt ganz unten.
    var y = schal.bottom;
    for (final h in roh) {
      teile.add(Rect.fromLTRB(schal.left, y - h * faktor, schal.right, y));
      y -= h * faktor;
    }
  }

  static const teil = 0.6, schalbreite = 13;

  final Size g;
  final List<Strickstueck> stuecke;
  final int garne;
  final bool hoch;
  late final Rect schal, karte;
  late final Offset nadel;
  late final double m, radius, faktor;
  final knaeuel = <Offset>[];
  final teile = <Rect>[];

  double get breite => 21 * m;

  /// Fester Zug macht die Reihen flach.
  static double reihenhoehe(double zug) => ui.lerpDouble(2.75, 1.2, zug)!;
  static double _mittel(List<Masche?> r) => r.fold(0.0, (s, x) => s + (x?.zug ?? 0.5)) / r.length;

  /// Wie weit die Hand von den Nadeln weg ist: ganz nah null, unten bei den Knäueln eins.
  double zug(Offset p) {
    final weit = (knaeuel.first.dy - nadel.dy) * 0.96, nah = weit * 0.3;
    return (((p - nadel).distance - nah) / (weit - nah)).clamp(0.0, 1.0);
  }

  /// Wo man antippen kann: Das halbe Stück an der Nadel ist sonst zu schmal.
  Rect feld(int i) => teile[i].height < 4 ? Rect.fromLTRB(teile[i].left, teile[i].bottom - 5, teile[i].right, teile[i].bottom) : teile[i];

  /// Die Reihen, an denen man ein Stück erkennt. Die älteste zuerst.
  static List<List<Masche?>> muster(Strickstueck s) {
    final z = math.Random(40 + s.nr);
    List<Masche?> reihe(double zug, {int bis = schalbreite, int? faellt}) => [for (var i = 0; i < schalbreite; i++) i >= bis ? null : Masche(zug + (z.nextDouble() - 0.5) * 0.06, faellt: i == faellt)];
    return switch (s.art) {
      Machart.locker => [for (var i = 0; i < 5; i++) reihe(0.05)],
      Machart.fest => [for (var i = 0; i < 9; i++) reihe(1)],
      Machart.gefallen => [for (var i = 0; i < 6; i++) reihe(0.5, faellt: i == 4 ? 6 : null)],
      Machart.gleich => [for (var i = 0; i < StrickenSpiel.reihen; i++) reihe(0.6)],
      Machart.halb => [reihe(0.5, bis: 7)],
    };
  }
}

class Strickmaler {
  Strickmaler(this.p, this.s, {required this.dichte}) {
    grund = rastere(p.g * dichte, (c) {
      c.scale(dichte);
      _tisch(c);
    });
    for (final g in s.garne) {
      final r = p.radius + 1;
      _knaeuel.add(rastere(Size.square(2 * r) * dichte, (c) {
        c
          ..scale(dichte)
          ..translate(r, r);
        _einKnaeuel(c, p.radius, farbe(g.id));
      }));
    }
  }

  final Strickplan p;
  final StrickenSpiel s;
  final double dichte;
  late final ui.Image grund;
  final _knaeuel = <ui.Image>[];
  final _karten = <int, ui.Image>{};
  final _fertige = <ui.Picture>[];
  Strickprobe? _probe;
  int _gefallen = 0;

  void dispose() {
    for (final b in [grund, ..._knaeuel, ..._karten.values]) {
      b.dispose();
    }
    _vergiss();
  }

  void _vergiss() {
    for (final b in _fertige) {
      b.dispose();
    }
    _fertige.clear();
  }

  Color farbe(String garn) => parseHex('#${s.garne.where((g) => g.id == garn).firstOrNull?.farbe ?? 'E59BB0'}') ?? const Color(0xFFE59BB0);

  static Paint _z(Color f, double b) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = b
    ..color = f;

  // ------------------------------------------------------------------- Maschen

  /// Eine Masche: ein kleines V aus zwei Blättern. Locker sind sie dünn und weit, fest sind sie dick und eng.
  static void _masche(Canvas c, double x, double y, double b, double h, double zug, Color f) {
    final dick = ui.lerpDouble(0.74, 1.04, zug)!;
    for (final v in const [-1.0, 1.0]) {
      final innen = 0.27 - 0.24 * dick, aussen = 0.27 + 0.24 * dick;
      final blatt = Path()
        ..moveTo(x + v * b * 0.02, y + h * 1.16)
        ..quadraticBezierTo(x + v * b * innen, y + h * 0.42, x + v * b * (innen + 0.22), y - h * 0.1)
        ..quadraticBezierTo(x + v * b * (aussen + 0.04), y + h * 0.06, x + v * b * aussen * 0.94, y + h * 0.5)
        ..quadraticBezierTo(x + v * b * 0.27, y + h, x + v * b * 0.02, y + h * 1.16)
        ..close();
      c
        ..drawPath(blatt, Paint()..color = v < 0 ? ton(f, 0.06) : ton(f, -0.06))
        ..drawPath(blatt, _z(ton(f, -0.34).withValues(alpha: 0.55), b * 0.035))
        ..drawPath(
          Path()
            ..moveTo(x + v * b * 0.12, y + h * 0.84)
            ..quadraticBezierTo(x + v * b * 0.2, y + h * 0.4, x + v * b * 0.38, y + h * 0.12),
          _z(ton(f, v < 0 ? 0.3 : 0.14), b * 0.07),
        );
    }
  }

  /// Eine Reihe ab [links] mit Platz für alle Maschen. Wo eine gefallen ist, laufen Sprossen nach unten.
  static void _reihe(Canvas c, List<Masche?> r, double breite, double h, Color f, Set<int> leiter) {
    final b = breite / r.length;
    for (final (i, m) in r.indexed) {
      if (m == null) continue;
      final x = (i + 0.5) * b;
      if (m.faellt || leiter.contains(i)) {
        c
          ..drawPath(Path()..moveTo(x - b * 0.56, h * 0.42)..quadraticBezierTo(x, h * 0.9, x + b * 0.56, h * 0.42), _z(ton(f, -0.4), b * 0.17))
          ..drawPath(Path()..moveTo(x - b * 0.56, h * 0.38)..quadraticBezierTo(x, h * 0.84, x + b * 0.56, h * 0.38), _z(ton(f, -0.06), b * 0.12));
      } else {
        _masche(c, x, 0, b, h, m.zug, f);
      }
    }
  }

  /// In welchen Spalten von Reihe [i] eine Laufmasche von weiter oben ankommt.
  static Set<int> _leiter(List<List<Masche?>> reihen, int i) => {
    for (var o = i + 1; o < reihen.length && o <= i + 3; o++)
      for (final (k, m) in reihen[o].indexed)
        if (m?.faellt ?? false) k,
  };

  // ------------------------------------------------------------- Was liegen bleibt

  void _tisch(Canvas c) {
    final alles = Offset.zero & p.g, st = Stift(c, 88);
    // Bretter der Theke, quer.
    const holz = Color(0xFF8A5F3C);
    final h = p.hoch ? 13.5 : 11.0;
    c.drawRect(alles, Paint()..color = ton(holz, -0.45));
    for (var y = -2.0, i = 0; y < alles.bottom; y += h, i++) {
      final r = Rect.fromLTWH(-1, y + 0.15, p.g.width + 2, h - 0.3);
      c.drawRect(r, Paint()..color = ton(holz, const [-0.05, 0.04, -0.1, 0.01][i % 4]));
      for (var k = 0; k < 16; k++) {
        final o = Offset(st.z.zwischen(-6, p.g.width), y + st.z.zwischen(0.8, h - 0.8)), w = st.z.zwischen(8, 34);
        st.linie(Path()..moveTo(o.dx, o.dy)..quadraticBezierTo(o.dx + w / 2, o.dy + st.z.zwischen(-0.7, 0.7), o.dx + w, o.dy), ton(holz, -0.32).withValues(alpha: st.z.zwischen(0.18, 0.5)), st.z.zwischen(0.08, 0.22));
      }
      c.drawRect(Rect.fromLTWH(-1, y + 0.15, p.g.width + 2, 0.22), Paint()..color = const Color(0x2EFFE3B8));
    }
    // Lampenlicht von oben, am Rand Abend.
    c
      ..drawRect(alles, Paint()..shader = ui.Gradient.radial(Offset(p.nadel.dx, p.nadel.dy + 6), alles.longestSide * 0.62, const [Color(0x40FFD793), Color(0x00000000), Color(0xA8080406)], const [0, 0.42, 1]))
      ..drawRect(Rect.fromLTWH(0, 0, p.g.width, 24), Paint()..shader = ui.Gradient.linear(Offset.zero, const Offset(0, 24), const [Color(0xD8080406), Color(0x00080406)]));
    _derSchal(c);
  }

  void _derSchal(Canvas c) {
    final r = p.schal, st = Stift(c, 12);
    // Der Schatten folgt der Kante: Locker geht der Schal auseinander, fest zieht er sich zusammen.
    final links = <Offset>[], rechts = <Offset>[];
    final reihen = <(List<Masche?>, Color, Set<int>, Rect)>[];
    for (final t in s.stuecke) {
      final m = Strickplan.muster(t), roh = [for (final x in m) Strickplan.reihenhoehe(Strickplan._mittel(x)) * p.faktor];
      var y = p.teile[t.nr].bottom;
      for (final (i, x) in m.indexed) {
        final w = r.width * ui.lerpDouble(1.06, 0.88, Strickplan._mittel(x))!;
        final q = Rect.fromLTWH(r.center.dx - w / 2, y - roh[i], w, roh[i]);
        reihen.add((x, farbe(t.garn), _leiter(m, i), q));
        if (t.art != Machart.halb) {
          links.insert(0, q.centerLeft);
          rechts.add(q.centerRight);
        }
        y -= roh[i];
      }
    }
    final oben = s.stuecke.last.art == Machart.halb ? p.teile.last.bottom : r.top;
    final form = Path()
      ..moveTo(links.first.dx, oben)
      ..addPolygon([Offset(links.first.dx, oben), Offset(rechts.last.dx, oben), ...rechts.reversed, Offset(rechts.first.dx, r.bottom), Offset(links.last.dx, r.bottom), ...links.reversed], true);
    st.schatten(form, h: 1.6, staerke: 0.8);
    c.drawPath(form, Paint()..color = const Color(0xFF5E4038));
    for (final (x, f, _, q) in reihen) {
      c.drawRect(Rect.fromLTRB(q.left + 0.3, q.top - 0.1, x.contains(null) ? q.left + q.width * x.indexOf(null) / x.length : q.right - 0.3, q.bottom + 0.2), Paint()..color = ton(f, -0.42));
    }
    for (final (x, f, l, q) in reihen) {
      c
        ..save()
        ..translate(q.left, q.top);
      _reihe(c, x, q.width, q.height, f, l);
      c.restore();
    }
    // Fransen am Anfang.
    final f = farbe(s.stuecke.first.garn);
    for (var i = 0; i < 9; i++) {
      final x = r.left + 0.6 + i * (r.width - 1.2) / 8;
      st.strang(Path()..moveTo(x, r.bottom - 0.2)..quadraticBezierTo(x + st.z.zwischen(-0.8, 0.8), r.bottom + 1.4, x + st.z.zwischen(-0.9, 0.9), r.bottom + 2.6), f, 0.42);
    }
    // Oben steckt noch die Nadel, und von der letzten Masche hängt der Faden.
    final n = Offset(r.left - 2.2, r.top - 0.5), e = Offset(r.right + 2.4, r.top - 1.4);
    nadeln(c, n, e, st);
    final letzte = Strickplan.muster(s.stuecke.last).last, bis = letzte.contains(null) ? letzte.indexOf(null) : letzte.length, x = r.left + r.width * bis / letzte.length;
    for (var i = 0; i < letzte.length; i++) {
      final u = r.left + (i + 0.5) * r.width / letzte.length, y = ui.lerpDouble(n.dy, e.dy, (u - n.dx) / (e.dx - n.dx))!;
      st.linie(Path()..moveTo(u - 0.3, p.teile.last.bottom - (i < bis ? p.teile.last.height * 0.9 : 0))..lineTo(u - 0.2, y - 0.5)..quadraticBezierTo(u, y - 0.9, u + 0.25, y - 0.4), i < bis ? farbe(s.stuecke.last.garn) : farbe(s.stuecke.last.garn), 0.34);
    }
    st.strang(Path()..moveTo(x, r.top + 0.6)..cubicTo(r.right + 1.2, r.top + 0.4, r.right + 2.6, r.top + 3.4, r.right + 1.2, r.top + 6)..cubicTo(r.right + 0.4, r.top + 8, r.right + 2.8, r.top + 9, r.right + 2, r.top + 11.5), farbe(s.stuecke.last.garn), 0.45);
  }

  /// Eine Stricknadel mit Knopf bei [a] und Spitze bei [b].
  void nadeln(Canvas c, Offset a, Offset b, Stift st) {
    final d = (b - a) / (b - a).distance, q = Offset(-d.dy, d.dx) * 0.36, form = Path()..addPolygon([a + q, b - d * 2.4 + q * 0.9, b, b - d * 2.4 - q * 0.9, a - q], true);
    st.metall(form, const Color(0xFF9CA9B4), h: 0.5);
    st.koerper(kreisPfad(a, 0.95), const Color(0xFFC8763E), h: 0.6, glanz: 0.7);
  }

  void _einKnaeuel(Canvas c, double r, Color f) {
    final st = Stift(c, 5), ball = kreisPfad(Offset.zero, r);
    st.koerper(ball, ton(f, -0.12), h: 0.2, glanz: 0.1);
    c
      ..save()
      ..clipPath(ball);
    // Drei Lagen Faden, jede in eine andere Richtung gewickelt.
    for (final (w, n) in const [(0.5, 11), (2.3, 10), (-0.9, 8)]) {
      c
        ..save()
        ..rotate(w);
      for (var i = 0; i < n; i++) {
        final y = (i - (n - 1) / 2) * r * (n == 8 ? 0.13 : 0.2), b = math.sqrt(math.max(0, r * r - y * y)) * (n == 8 ? 0.94 : 1.05);
        final bogen = Path()..moveTo(-b, y * 0.5)..quadraticBezierTo(0, y * 1.5, b, y * 0.5);
        c
          ..drawPath(bogen.shift(const Offset(0.05, 0.2)), _z(ton(f, -0.4), 0.72))
          ..drawPath(bogen, _z(ton(f, 0.02 * (i % 3) - 0.01), 0.56))
          ..drawPath(bogen.shift(const Offset(0, -0.12)), _z(ton(f, 0.24).withValues(alpha: 0.7), 0.14));
      }
      c.restore();
    }
    c
      ..drawCircle(Offset.zero, r, Paint()..shader = ui.Gradient.radial(Offset(-r * 0.35, -r * 0.45), r * 1.5, const [Color(0x33FFFFFF), Color(0x00000000), Color(0x77180A10)], const [0, 0.45, 1]))
      ..restore();
  }

  // ------------------------------------------------------------------- Was lebt

  void knaeuel(Canvas c, int i, double w, {double huepft = 0, double leuchtet = 0}) {
    final o = p.knaeuel[i] - Offset(0, huepft), b = _knaeuel[i], r = p.radius + 1;
    c.drawOval(Rect.fromCenter(center: p.knaeuel[i] + Offset(0.6, p.radius * 0.86), width: p.radius * 2, height: p.radius * 0.5), Paint()..color = const Color(0x66100806)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.9));
    if (leuchtet > 0) c.drawCircle(o, p.radius + 1.1, _z(const Color(0xFFFFD36A).withValues(alpha: leuchtet), 0.6));
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(w)
      ..drawImageRect(b, Offset.zero & Size(b.width.toDouble(), b.height.toDouble()), Rect.fromCircle(center: Offset.zero, radius: r), Paint()..filterQuality = FilterQuality.medium)
      ..restore();
  }

  /// Die Karten: oben die, die gerade dran ist. [um] schiebt sie unter den Stapel.
  void karten(Canvas c, double um) {
    final n = s.stapel.length;
    for (var k = math.min(n, 3) - 1; k > 0; k--) {
      final r = p.karte.shift(Offset(0.7 * k, 0.6 * k));
      Stift(c, 3).papier(Path()..addRRect(RRect.fromRectAndRadius(r, const Radius.circular(0.7))), ton(const Color(0xFFF4EAD3), -0.07 * k), h: 0.4, fasern: 0);
    }
    if (n == 0) return;
    final i = s.stapel.first, b = _karten[i] ??= rastere((p.karte.size + const Offset(2, 2)) * dichte, (c) {
      final r = Offset.zero & p.karte.size;
      c
        ..scale(dichte)
        ..translate(1, 0.6);
      Stift(c, 30 + i).papier(Path()..addRRect(RRect.fromRectAndRadius(r, const Radius.circular(0.7))), const Color(0xFFF6EEDB), h: 0.5, fasern: 14);
      c.drawRect(Rect.fromLTRB(r.left, r.top + 2, r.right, r.top + 2.2), Paint()..color = const Color(0x55B9543A));
      _schreibe(c, s.stuecke[i].stunde, Rect.fromLTRB(1.8, 2.8, r.right - 1.8, r.bottom - (n > 1 ? 2.4 : 1)), p.hoch ? 3.5 : 3.2);
    });
    final d = Offset((1 - um) * p.karte.width * 0.3, -(1 - um) * 2);
    c.drawImageRect(b, Offset.zero & Size(b.width.toDouble(), b.height.toDouble()), (p.karte.topLeft - const Offset(1, 0.6) + d) & (p.karte.size + const Offset(2, 2)), Paint()..filterQuality = FilterQuality.medium..color = Color.fromRGBO(0, 0, 0, um.clamp(0.0, 1.0)));
    // Ein Pfeil im Kreis: Hier darf man blättern.
    if (n > 1 && s.lage == Stricklage.still) {
      final o = p.karte.bottomRight - const Offset(2.4, 2.2) + d;
      c
        ..drawArc(Rect.fromCircle(center: o, radius: 1.1), -0.4, 4.9, false, _z(const Color(0xCCB9543A), 0.34))
        ..drawPath(Path()..moveTo(o.dx + 1.75, o.dy - 0.95)..lineTo(o.dx + 1.15, o.dy + 0.25)..lineTo(o.dx + 0.35, o.dy - 0.8)..close(), Paint()..color = const Color(0xCCB9543A));
    }
  }

  void _schreibe(Canvas c, String t, Rect r, double gross) {
    TextPainter satz(double x) => TextPainter(
      text: TextSpan(text: t, style: TextStyle(fontFamily: MSchriftFamilie.papierHand, fontSize: x * 10, height: 1.12, color: const Color(0xFF3A2E2A))),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    )..layout(maxWidth: r.width * 10);
    var x = gross, tp = satz(x);
    while (x > 1 && tp.height / 10 > r.height) {
      tp.dispose();
      tp = satz(x *= 0.94);
    }
    c
      ..save()
      ..translate(r.center.dx - tp.width / 20, r.center.dy - tp.height / 20)
      ..scale(0.1);
    tp.paint(c, Offset.zero);
    c.restore();
    tp.dispose();
  }

  /// Ein Stück im Schal hervorheben, und an fertigen hängt ein kleiner Zettel mit Haken.
  void stueck(Canvas c, int i, {double glanz = 0, double zettel = 0, Color farbe = const Color(0xFFFFD36A)}) {
    final r = p.feld(i);
    if (glanz > 0) {
      final q = RRect.fromRectAndRadius(r.inflate(0.5), const Radius.circular(0.8));
      c
        ..drawRRect(q, Paint()..color = farbe.withValues(alpha: 0.2 * glanz))
        ..drawRRect(q, _z(farbe.withValues(alpha: glanz), 0.5));
    }
    if (zettel <= 0) return;
    final o = Offset(p.schal.right + 0.9, r.center.dy);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(zettel)
      ..rotate(-0.12 + 0.07 * (i % 3));
    Stift(c, 9).papier(Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-1.7, -1.5, 3.8, 3), const Radius.circular(0.5))), const Color(0xFFF6EEDB), h: 0.4, fasern: 0);
    c
      ..drawPath(Path()..moveTo(-0.8, 0.05)..lineTo(-0.1, 0.8)..lineTo(1.3, -0.8), _z(const Color(0xFF3E7C4C), 0.5))
      ..restore();
  }

  /// Die Nadeln mit dem, was daran hängt. [klick] 0..1 ist der Takt, [faden] die Hand.
  void arbeit(Canvas c, Offset? faden, double klick, double t, {required int? ball, double weg = 0, Offset ziel = Offset.zero}) {
    final pr = s.probe, st = Stift(c, 21), b = p.breite;
    if (pr != _probe || (pr?.maschen.where((m) => m.faellt).length ?? 0) != _gefallen || _fertige.length > (pr?.voll ?? 0)) {
      _vergiss();
      _probe = pr;
      _gefallen = pr?.maschen.where((m) => m.faellt).length ?? 0;
    }
    final o = Offset.lerp(p.nadel, ziel, weg)!, k = 1 - weg * 0.45, da = pr?.maschen.length ?? 0, teil = da % StrickenSpiel.breite, hin = (da ~/ StrickenSpiel.breite).isEven;
    var x = o.dx + (hin ? -1 : 1) * b * (0.5 - teil / StrickenSpiel.breite) * (teil == 0 && da > 0 && s.lage != Stricklage.strickt ? -1 : 1);
    if (pr == null) x = o.dx;
    if (pr != null) {
      final f = farbe(pr.garn);
      c
        ..save()
        ..translate(o.dx, o.dy + 0.5)
        ..scale(k)
        ..translate(-b / 2, 0);
      List<Masche?> zeile(int r) {
        final m = <Masche?>[...pr.maschen.skip(r * StrickenSpiel.breite).take(StrickenSpiel.breite)];
        while (m.length < StrickenSpiel.breite) {
          m.add(null);
        }
        return r.isEven ? m : m.reversed.toList();
      }

      final alle = [for (var r = 0; r * StrickenSpiel.breite < da; r++) zeile(r)];
      var y = 0.0;
      for (var r = alle.length - 1; r >= 0; r--) {
        final voll = r < pr.voll, zug = pr.reihe(r), h = Strickplan.reihenhoehe(zug) * p.m, w = b * ui.lerpDouble(1.08, 0.86, zug)!, oben = r == alle.length - 1 && !voll ? h * math.min(1, teil / 3) : h;
        c
          ..save()
          ..translate((b - w) / 2, y);
        if (voll && r < pr.voll - 1 - (_gefallen > 0 ? 3 : 0)) {
          while (_fertige.length <= r) {
            final n = _fertige.length, zn = pr.reihe(n), auf = ui.PictureRecorder(), cn = Canvas(auf), hn = Strickplan.reihenhoehe(zn) * p.m, wn = b * ui.lerpDouble(1.08, 0.86, zn)!;
            _unter(cn, alle[n], wn, hn, f);
            _reihe(cn, alle[n], wn, hn, f, _leiter(alle, n));
            _fertige.add(auf.endRecording());
          }
          c.drawPicture(_fertige[r]);
        } else {
          _unter(c, alle[r], w, h, f);
          _reihe(c, alle[r], w, h, f, _leiter(alle, r));
        }
        c.restore();
        y += oben;
      }
      // Die offenen Schlaufen auf den Nadeln.
      for (var i = 0; i < StrickenSpiel.breite; i++) {
        final u = (i + 0.5) * b / StrickenSpiel.breite;
        if (da < StrickenSpiel.breite && (hin ? i >= da : i < StrickenSpiel.breite - da)) continue;
        c.drawPath(Path()..moveTo(u - 0.4 * p.m, 0.4)..quadraticBezierTo(u - 0.2, -1.7 * p.m, u + 0.5 * p.m, -0.2), _z(ton(f, -0.05), 0.5 * p.m));
      }
      c.restore();
      if (weg > 0.2) return;
    }
    // Die beiden Nadeln kreuzen sich da, wo gerade gestrickt wird.
    final z = math.sin(klick * 2 * math.pi), q = b / 2 + 7 * p.m;
    nadeln(c, Offset(o.dx - q, o.dy - 3.2 - 0.5 * z), Offset(x + 2.6, o.dy + 0.2 + 0.4 * z), st);
    nadeln(c, Offset(o.dx + q, o.dy - 3.4 + 0.6 * z), Offset(x - 2.6 + 0.9 * z, o.dy + 0.1 - 0.7 * z), st);
    if (pr == null || ball == null) return;
    // Der Faden: von der Nadel zur Hand und weiter zum Knäuel. Ohne Zug hängt er durch.
    final f = farbe(pr.garn), von = Offset(x, o.dy), hand = faden ?? Offset(x + 5, o.dy + 14 * p.m), locker = faden == null ? 1.0 : 1 - s.zug, zittert = faden != null && s.zug > 0.8 ? 0.14 * math.sin(t * 60) : 0.0;
    final seite = hand.dx >= o.dx ? 1.0 : -1.0, bk = p.knaeuel[ball] - Offset(0, p.radius * 0.7);
    st.strang(
      Path()
        ..moveTo(von.dx, von.dy)
        ..cubicTo(von.dx + seite * locker * 9 + zittert, von.dy + 3 + locker * 9, hand.dx + seite * locker * 7 + zittert, hand.dy - 3 + locker * 5, hand.dx, hand.dy)
        ..cubicTo(hand.dx - seite * locker * 6, hand.dy + 3 + locker * 5, bk.dx + seite * 3 * locker, bk.dy - 4, bk.dx, bk.dy),
      f,
      0.55,
    );
  }

  void _unter(Canvas c, List<Masche?> r, double w, double h, Color f) {
    final von = r.indexWhere((m) => m != null), bis = r.lastIndexWhere((m) => m != null) + 1;
    c.drawRect(Rect.fromLTRB(w * von / r.length + 0.2, -0.1, w * bis / r.length - 0.2, h + 0.25), Paint()..color = ton(f, -0.5).withValues(alpha: 0.7));
  }

  /// Der kleine Zähler am Ende der Nadel.
  void zaehler(Canvas c, int n, double ruck) {
    final r = Rect.fromCenter(center: Offset(p.nadel.dx + p.breite / 2 + 3 * p.m, p.nadel.dy + 4.4 * p.m), width: 5.4, height: 4.2), st = Stift(c, 6);
    st.koerper(Path()..addRRect(RRect.fromRectAndRadius(r, const Radius.circular(1.1))), const Color(0xFF3F7F7A), h: 0.7, glanz: 0.6);
    final f = Rect.fromCenter(center: r.center, width: 3.6, height: 2.9);
    c
      ..drawRRect(RRect.fromRectAndRadius(f, const Radius.circular(0.5)), Paint()..color = const Color(0xFFF8F3E4))
      ..save()
      ..clipRect(f);
    maleText(c, '$n', f.center + Offset(0, (1 - ruck) * -2.6), 2.5, const Color(0xFF2B2622));
    if (ruck < 1 && n > 0) maleText(c, '${n - 1}', f.center + Offset(0, ruck * 2.6), 2.5, const Color(0xFF2B2622));
    c.restore();
  }
}
