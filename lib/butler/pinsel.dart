import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/painting.dart' show TextPainter, TextSpan;

import '../stil/stil.dart';
import 'aufgabe.dart';

/// Der Malkasten der kleinen Aufgaben: flache Formen mit einer Schattenseite, weiße Handschuhe, Gäste und Zimmer.
abstract final class Bunt {
  static const tinte = Color(0xFF2B1A22), weiss = Color(0xFFFFFBF2), handschuh = Color(0xFFFDFBFF), naht = Color(0xFFC9C3DA);
  static const frack = Color(0xFF26222E), frackDunkel = Color(0xFF17141D), gold = Color(0xFFF2C14E), goldDunkel = Color(0xFFB77F22), goldHell = Color(0xFFFFE9A8);
  static const silber = Color(0xFFD9DEEA), silberDunkel = Color(0xFF8E97AF), silberHell = Color(0xFFFFFFFF);
  static const porzellan = Color(0xFFFDF6EC), porzellanDunkel = Color(0xFFD8C9C0), blau = Color(0xFF3F6FB5), rot = Color(0xFFD0453E), rosa = Color(0xFFF0A3A6);
  static const gruen = Color(0xFF4C9A6A), holz = Color(0xFF9A5B34), holzDunkel = Color(0xFF6E3B20), holzHell = Color(0xFFC98650), tee = Color(0xFFB4561E);
}

Color dunkler(Color c, [double um = 0.22]) => Color.lerp(c, const Color(0xFF2A1030), um)!;
Color heller(Color c, [double um = 0.3]) => Color.lerp(c, const Color(0xFFFFF6E0), um)!;

final Paint _p = Paint();
Paint fuell(Color c) => _p
  ..color = c
  ..shader = null
  ..style = PaintingStyle.fill
  ..maskFilter = null
  ..strokeWidth = 0;

Paint stift(Color c, double dicke, {bool rund = true}) => _p
  ..color = c
  ..shader = null
  ..maskFilter = null
  ..style = PaintingStyle.stroke
  ..strokeWidth = dicke
  ..strokeCap = rund ? StrokeCap.round : StrokeCap.butt
  ..strokeJoin = StrokeJoin.round;

extension Malen on Canvas {
  void kreis(Offset m, double r, Color f) => drawCircle(m, r, fuell(f));
  void oval(Rect r, Color f) => drawOval(r, fuell(f));
  void kasten(Rect r, Color f, [double rund = 0]) => rund == 0 ? drawRect(r, fuell(f)) : drawRRect(RRect.fromRectAndRadius(r, Radius.circular(rund)), fuell(f));
  void strich(Offset a, Offset b, double dicke, Color f) => drawLine(a, b, stift(f, dicke));
  void zug(Path p, double dicke, Color f) => drawPath(p, stift(f, dicke));
  void flaeche(Path p, Color f) => drawPath(p, fuell(f));

  /// Eine Form mit Schatten rechts unten, wie ausgeschnitten und von links oben beleuchtet.
  void form(Path p, Color f, {Color? schatten, Offset licht = const Offset(-7, -5)}) {
    save();
    clipPath(p);
    drawPath(p, fuell(schatten ?? dunkler(f)));
    translate(licht.dx, licht.dy);
    drawPath(p, fuell(f));
    restore();
  }

  void ball(Offset m, double r, Color f, {Color? schatten}) => form(Path()..addOval(Rect.fromCircle(center: m, radius: r)), f, schatten: schatten, licht: Offset(-r * 0.2, -r * 0.16));
  void block(Rect r, Color f, {double rund = 6, Color? schatten, Offset licht = const Offset(-7, -5)}) => form(Path()..addRRect(RRect.fromRectAndRadius(r, Radius.circular(rund))), f, schatten: schatten, licht: licht);

  /// Der weiche Fleck unter allem, was steht.
  void boden(Offset m, double breit, [double hoch = 0.22, double stark = 0.28]) => drawOval(Rect.fromCenter(center: m, width: breit, height: breit * hoch), fuell(Color.fromRGBO(20, 6, 24, stark)));

  void schein(Offset m, double r, Color f) => drawCircle(
    m,
    r,
    _p
      ..style = PaintingStyle.fill
      ..maskFilter = null
      ..color = const Color(0xFFFFFFFF)
      ..shader = Gradient.radial(m, r, [f, f.withValues(alpha: 0)]),
  );

  void verlauf(Rect r, List<Color> farben, {bool quer = false}) => drawRect(
    r,
    _p
      ..style = PaintingStyle.fill
      ..maskFilter = null
      ..color = const Color(0xFFFFFFFF)
      ..shader = Gradient.linear(r.topLeft, quer ? r.topRight : r.bottomLeft, farben, [for (var i = 0; i < farben.length; i++) i / (farben.length - 1)]),
  );

  /// Kleiner Stern für alles, was glänzt.
  void funkel(Offset m, double r, [Color f = Bunt.weiss]) {
    if (r <= 0.5) return;
    final p = Path()..moveTo(m.dx, m.dy - r);
    for (var i = 1; i <= 8; i++) {
      final w = i * math.pi / 4 - math.pi / 2, d = i.isEven ? r : r * 0.26;
      p.lineTo(m.dx + math.cos(w) * d, m.dy + math.sin(w) * d);
    }
    drawPath(p, fuell(f));
  }

  void um(Offset m, double dreh, void Function() malt, {double gross = 1, bool spiegel = false}) {
    save();
    translate(m.dx, m.dy);
    if (dreh != 0) rotate(dreh);
    if (gross != 1 || spiegel) scale(spiegel ? -gross : gross, gross);
    malt();
    restore();
  }
}

/// Haltungen des weißen Handschuhs. Ursprung ist das Handgelenk, die Finger zeigen nach oben, gemalt ist die rechte Hand.
enum Haltung { offen, zeig, zange, faust, flach }

void handschuh(Canvas c, Offset ort, Haltung h, {double dreh = 0, bool links = false, double gross = 1, double arm = 640, Color aermel = Bunt.frack, Color aermelDunkel = Bunt.frackDunkel}) => c.um(ort, dreh, spiegel: links, gross: gross, () {
  const w = Bunt.handschuh, s = Bunt.naht;
  // Ärmel, Manschette, Knopf.
  c.block(Rect.fromLTRB(-31, 30, 31, 30 + arm), aermel, rund: 7, schatten: aermelDunkel);
  c.block(const Rect.fromLTRB(-28, 12, 28, 40), Bunt.weiss, rund: 5, schatten: const Color(0xFFD9D2E2));
  c.kreis(const Offset(15, 27), 5, Bunt.goldDunkel);
  c.kreis(const Offset(14, 26), 3.6, Bunt.gold);
  void finger(double x, double y, double lang, double dick, double dreh) => c.um(Offset(x, y), dreh, () => c.block(Rect.fromLTRB(-dick / 2, -lang, dick / 2, 8), w, rund: dick / 2, schatten: s, licht: const Offset(-4, -2)));
  switch (h) {
    case Haltung.offen:
      finger(-21, -42, 40, 16, -0.24);
      finger(-7, -50, 48, 17, -0.07);
      finger(9, -50, 46, 17, 0.08);
      finger(23, -42, 37, 15, 0.26);
      finger(-25, -8, 42, 18, -0.95);
      c.block(const Rect.fromLTRB(-29, -56, 30, 18), w, rund: 22, schatten: s);
      for (final x in const [-10.0, 1.0, 12.0]) {
        c.strich(Offset(x, -40), Offset(x * 0.9, -18), 2.4, s);
      }
    case Haltung.zeig:
      finger(-15, -46, 58, 18, -0.02);
      c.block(const Rect.fromLTRB(-28, -54, 30, 18), w, rund: 20, schatten: s);
      for (final (i, x) in const [2.0, 13.0, 23.0].indexed) {
        c.block(Rect.fromLTWH(x - 6, -60 + i * 3, 12, 30), w, rund: 6, schatten: s, licht: const Offset(-3, -2));
      }
      finger(-20, -12, 36, 17, 0.75);
    case Haltung.zange:
      finger(19, -44, 34, 15, 0.42);
      finger(10, -48, 42, 16, 0.24);
      finger(-6, -48, 48, 17, -0.02);
      finger(-24, -22, 62, 18, 0.2);
      c.block(const Rect.fromLTRB(-29, -54, 30, 18), w, rund: 22, schatten: s);
    case Haltung.faust:
      c.block(const Rect.fromLTRB(-31, -56, 32, 18), w, rund: 20, schatten: s);
      for (var i = 0; i < 4; i++) {
        c.block(Rect.fromLTWH(-29 + i * 15.0, -62, 15, 32), w, rund: 7.5, schatten: s, licht: const Offset(-3, -2));
      }
      finger(-24, -14, 38, 17, 1.25);
    case Haltung.flach:
      // Von der Seite: die Handfläche trägt etwas.
      final p = Path()
        ..moveTo(-20, 20)
        ..cubicTo(-26, -6, -46, -20, -66, -26)
        ..cubicTo(-76, -30, -72, -42, -60, -40)
        ..lineTo(58, -40)
        ..cubicTo(74, -40, 76, -26, 60, -22)
        ..cubicTo(34, -16, 22, -2, 20, 20)
        ..close();
      c.form(p, w, schatten: s);
      c.strich(const Offset(-40, -30), const Offset(40, -30), 2.2, s);
  }
});

/// Die Gäste. Jeder ist aus denselben wenigen Teilen gemacht und doch jemand Bestimmtes.
enum Haar { glatze, scheitel, locken, dutt, turm, kranz, wild, bob }

enum Bart { kein, zwirbel, walross, spitz, pinsel }

enum Kopfputz { kein, zylinder, federhut, diadem, melone, haube }

enum Miene { ruhig, froh, streng, schreck, schlaf, kau }

typedef Gast = ({Color haut, Color haar, Haar frisur, Bart bart, Kopfputz hut, Color kleid, bool dame, bool monokel, bool brille, double breit});

const gaeste = <Gast>[
  (haut: Color(0xFFF2C6A4), haar: Color(0xFFE9E3DC), frisur: Haar.turm, bart: Bart.kein, hut: Kopfputz.diadem, kleid: Color(0xFF7B4FA0), dame: true, monokel: false, brille: false, breit: 1.05),
  (haut: Color(0xFFE9AE8C), haar: Color(0xFF8A4A2A), frisur: Haar.kranz, bart: Bart.walross, hut: Kopfputz.kein, kleid: Color(0xFF9B3A3A), dame: false, monokel: true, brille: false, breit: 1.2),
  (haut: Color(0xFF9A6243), haar: Color(0xFF2B1D22), frisur: Haar.locken, bart: Bart.kein, hut: Kopfputz.kein, kleid: Color(0xFF2F8F83), dame: true, monokel: false, brille: false, breit: 0.94),
  (haut: Color(0xFFF6D3B8), haar: Color(0xFF3A3340), frisur: Haar.scheitel, bart: Bart.zwirbel, hut: Kopfputz.zylinder, kleid: Color(0xFF35416E), dame: false, monokel: false, brille: false, breit: 0.92),
  (haut: Color(0xFFC98A62), haar: Color(0xFFDAD5D8), frisur: Haar.dutt, bart: Bart.kein, hut: Kopfputz.kein, kleid: Color(0xFF446E4A), dame: true, monokel: false, brille: true, breit: 1),
  (haut: Color(0xFF6F4632), haar: Color(0xFFBDB7BD), frisur: Haar.glatze, bart: Bart.spitz, hut: Kopfputz.kein, kleid: Color(0xFF5B3C78), dame: false, monokel: false, brille: true, breit: 1),
  (haut: Color(0xFFF4C9B0), haar: Color(0xFFE0A33C), frisur: Haar.bob, bart: Bart.kein, hut: Kopfputz.federhut, kleid: Color(0xFFD06A8C), dame: true, monokel: false, brille: false, breit: 0.95),
  (haut: Color(0xFFEDB48F), haar: Color(0xFFB4502A), frisur: Haar.wild, bart: Bart.pinsel, hut: Kopfputz.kein, kleid: Color(0xFFB98A34), dame: false, monokel: false, brille: false, breit: 1.06),
];

/// Die drei, um die sich die Geschichte dreht. Sie kommen in keiner Aufgabe vor.
const Gast madame = (haut: Color(0xFFEFC3A2), haar: Color(0xFF9FA3B8), frisur: Haar.dutt, bart: Bart.kein, hut: Kopfputz.kein, kleid: Color(0xFF26222F), dame: true, monokel: true, brille: false, breit: 0.9);
const Gast inspektor = (haut: Color(0xFFF0BFA0), haar: Color(0xFFA9A2A0), frisur: Haar.kranz, bart: Bart.pinsel, hut: Kopfputz.melone, kleid: Color(0xFFC2A878), dame: false, monokel: false, brille: false, breit: 1.08);
const Gast stiller = (haut: Color(0xFFF2CDB0), haar: Color(0xFFE6E3E6), frisur: Haar.scheitel, bart: Bart.kein, hut: Kopfputz.kein, kleid: Bunt.frack, dame: false, monokel: false, brille: false, breit: 0.88);

/// Kopf und Schultern. [m] ist die Mitte des Gesichts, bei [gross] eins ist der Kopf rund 110 hoch.
void gast(Canvas c, Gast g, Offset m, {double gross = 1, Miene miene = Miene.ruhig, double blick = 0, double nick = 0, double takt = 0, bool hut = true, bool haar = true, double koerper = 640}) => c.um(m, 0, gross: gross, () {
  final hautD = dunkler(g.haut, 0.2), b = g.breit;
  // Haar hinter dem Kopf.
  if (haar) {
    switch (g.frisur) {
      case Haar.locken:
        for (final (x, y, r) in const [(-44.0, -14.0, 28.0), (44.0, -14.0, 28.0), (-46.0, 18.0, 25.0), (46.0, 18.0, 25.0), (-26.0, -44.0, 30.0), (26.0, -44.0, 30.0), (0.0, -54.0, 32.0)]) {
          c.ball(Offset(x * b, y), r, g.haar);
        }
      case Haar.bob:
        c.block(Rect.fromLTRB(-56 * b, -52, 56 * b, 44), g.haar, rund: 34);
      case Haar.wild:
        final p = Path()..moveTo(-52 * b, 10);
        for (var i = 0; i <= 8; i++) {
          final w = math.pi + i * math.pi / 8;
          p.lineTo(math.cos(w) * 72 * b, -10 + math.sin(w) * 74);
          p.lineTo(math.cos(w + 0.2) * 52 * b, -10 + math.sin(w + 0.2) * 52);
        }
        c.form(p..close(), g.haar);
      case _:
    }
  }
  // Schultern.
  final kleid = Path()
    ..moveTo(-26, 52)
    ..cubicTo(-40, 66, -96 * b, 66, -104 * b, 118)
    ..lineTo(-112 * b, 62 + koerper)
    ..lineTo(112 * b, 62 + koerper)
    ..lineTo(104 * b, 118)
    ..cubicTo(96 * b, 66, 40, 66, 26, 52)
    ..close();
  c.form(kleid, g.kleid, licht: const Offset(-12, -6));
  if (g.dame) {
    c.form(Path()..addOval(Rect.fromCenter(center: const Offset(0, 62), width: 78, height: 44)), g.haut, schatten: hautD);
    for (var i = -4; i <= 4; i++) {
      c.kreis(Offset(i * 9.0, 72 + 9 * math.cos(i * 0.33)), 5, Bunt.porzellan);
    }
  } else {
    c.flaeche(Path()..addPolygon(const [Offset(-26, 54), Offset(26, 54), Offset(0, 128)], true), Bunt.weiss);
    c.form(Path()..addPolygon(const [Offset(-27, 54), Offset(-52, 70), Offset(-2, 140), Offset(-10, 92)], true), dunkler(g.kleid, 0.35));
    c.form(Path()..addPolygon(const [Offset(27, 54), Offset(52, 70), Offset(2, 140), Offset(10, 92)], true), dunkler(g.kleid, 0.35));
    schleife(c, const Offset(0, 66), 0, 1, Bunt.tinte);
  }
  c.um(Offset(0, nick * 7), nick * 0.06, () {
    c.block(const Rect.fromLTRB(-17, 26, 17, 66), hautD, rund: 12);
    // Ohren und Gesicht.
    c.kreis(Offset(-47 * b, 4), 11, hautD);
    c.kreis(Offset(47 * b, 4), 11, hautD);
    c.form(Path()..addRRect(RRect.fromRectAndCorners(Rect.fromLTRB(-46 * b, -52, 46 * b, 56), topLeft: const Radius.circular(44), topRight: const Radius.circular(44), bottomLeft: const Radius.circular(40), bottomRight: const Radius.circular(40))), g.haut, schatten: hautD);
    _haarVorn(c, g, haar);
    _gesicht(c, g, miene, blick, takt);
    if (hut) _hut(c, g);
  });
});

void _haarVorn(Canvas c, Gast g, bool haar) {
  if (!haar) return;
  final b = g.breit;
  switch (g.frisur) {
    case Haar.scheitel:
      c.form(
        Path()
          ..moveTo(-49 * b, 0)
          ..cubicTo(-58 * b, -66, 52 * b, -76, 50 * b, -2)
          ..cubicTo(44 * b, -30, 20, -34, -14, -34)
          ..cubicTo(-34, -32, -44 * b, -20, -49 * b, 0)
          ..close(),
        g.haar,
      );
    case Haar.dutt:
      c.ball(const Offset(0, -70), 24, g.haar);
      c.form(
        Path()
          ..moveTo(-50 * b, 4)
          ..cubicTo(-56 * b, -72, 56 * b, -72, 50 * b, 4)
          ..cubicTo(40 * b, -26, 14, -36, 0, -36)
          ..cubicTo(-14, -36, -40 * b, -26, -50 * b, 4)
          ..close(),
        g.haar,
      );
    case Haar.turm:
      for (final (x, y, r) in const [(-30.0, -48.0, 24.0), (30.0, -48.0, 24.0), (0.0, -56.0, 28.0), (-20.0, -84.0, 25.0), (20.0, -84.0, 25.0), (0.0, -112.0, 26.0)]) {
        c.ball(Offset(x * b, y), r, g.haar);
      }
      c.ball(Offset(-48 * b, 14), 11, g.haar);
      c.ball(Offset(48 * b, 14), 11, g.haar);
    case Haar.kranz:
      c.ball(Offset(-46 * b, -8), 17, g.haar);
      c.ball(Offset(46 * b, -8), 17, g.haar);
    case Haar.locken:
      for (var i = -2; i <= 2; i++) {
        c.ball(Offset(i * 18.0 * b, -44 + i.abs() * 5), 15, g.haar);
      }
    case Haar.bob:
      c.form(
        Path()
          ..moveTo(-52 * b, 8)
          ..cubicTo(-56 * b, -70, 56 * b, -70, 52 * b, 8)
          ..lineTo(42 * b, -16)
          ..lineTo(-42 * b, -16)
          ..close(),
        g.haar,
      );
    case Haar.wild:
      c.form(Path()..addPolygon([Offset(-48 * b, -14), Offset(-30 * b, -56), Offset(0, -62), Offset(32 * b, -54), Offset(48 * b, -14), const Offset(24, -34), const Offset(8, -26), const Offset(-10, -36), const Offset(-28, -24)], true), g.haar);
    case Haar.glatze:
      c.oval(const Rect.fromLTRB(-24, -46, -2, -34), heller(g.haut, 0.5));
  }
}

void _gesicht(Canvas c, Gast g, Miene m, double blick, double takt) {
  final braue = g.frisur == Haar.turm || g.frisur == Haar.dutt ? dunkler(g.haar, 0.45) : dunkler(g.haar, 0.15), blinzelt = m != Miene.schreck && (takt % 3.7) > 3.58;
  for (final s in const [-1.0, 1.0]) {
    final a = Offset(s * 19, -4);
    if (m == Miene.schlaf || blinzelt) {
      c.zug(Path()..addArc(Rect.fromCenter(center: a, width: 17, height: 10), 0.2, math.pi - 0.4), 3.4, Bunt.tinte);
    } else {
      final r = m == Miene.schreck ? 11.0 : 8.5;
      c.oval(Rect.fromCenter(center: a, width: r * 1.9, height: r * 2.2), Bunt.weiss);
      c.kreis(a + Offset(blick * 4, m == Miene.schreck ? 0 : 1), m == Miene.schreck ? 4 : 5, Bunt.tinte);
      if (g.dame) c.strich(a + Offset(s * 8, -7), a + Offset(s * 13, -11), 2.6, Bunt.tinte);
    }
    final hoch = switch (m) { Miene.schreck => -10.0, Miene.froh => -4.0, _ => 0.0 }, innen = switch (m) { Miene.streng => 5.0, Miene.schreck => -4.0, _ => 0.0 };
    c.strich(a + Offset(-s * 9, -16 + hoch + innen), a + Offset(s * 9, -17 + hoch - innen * 0.5), 4.4, braue);
  }
  if (g.brille) {
    for (final s in const [-1.0, 1.0]) {
      c.drawCircle(Offset(s * 19, -3), 15, stift(Bunt.goldDunkel, 2.8));
    }
    c.strich(const Offset(-5, -4), const Offset(5, -4), 2.8, Bunt.goldDunkel);
  }
  if (g.monokel) {
    c.drawCircle(const Offset(19, -3), 15, stift(Bunt.gold, 3.4));
    c.zug(Path()
      ..moveTo(33, 4)
      ..cubicTo(44, 30, 38, 60, 30, 84), 1.8, Bunt.gold);
  }
  // Nase.
  c.form(Path()..addOval(Rect.fromCenter(center: Offset(blick * 3, 13), width: 19, height: 17)), dunkler(g.haut, 0.12), schatten: dunkler(g.haut, 0.3), licht: const Offset(-3, -3));
  if (g.dame) {
    c.kreis(const Offset(-30, 18), 8, Bunt.rosa.withValues(alpha: 0.5));
    c.kreis(const Offset(30, 18), 8, Bunt.rosa.withValues(alpha: 0.5));
  }
  final lippe = g.dame ? const Color(0xFFB3363E) : dunkler(g.haut, 0.5);
  if (m == Miene.schreck) {
    c.oval(Rect.fromCenter(center: const Offset(0, 37), width: 17, height: 21), const Color(0xFF6A1F2A));
  } else if (m == Miene.kau) {
    c.oval(Rect.fromCenter(center: Offset(schwing(takt, 2) * 3, 34), width: 18 + schwing(takt, 2) * 5, height: 8), lippe);
  } else {
    final bogen = switch (m) { Miene.froh => 11.0, Miene.streng => -7.0, _ => 3.0 };
    c.zug(Path()
      ..moveTo(-13, 34 - bogen * 0.3)
      ..quadraticBezierTo(0, 34 + bogen, 13, 34 - bogen * 0.3), 4, lippe);
  }
  final bart = g.haar;
  switch (g.bart) {
    case Bart.zwirbel:
      for (final s in const [-1.0, 1.0]) {
        c.zug(Path()
          ..moveTo(s * 2, 25)
          ..cubicTo(s * 16, 22, s * 26, 34, s * 34, 20)
          ..cubicTo(s * 36, 14, s * 30, 11, s * 28, 16), 5, bart);
      }
    case Bart.walross:
      c.form(
        Path()
          ..moveTo(0, 19)
          ..cubicTo(24, 16, 36, 30, 34, 46)
          ..cubicTo(22, 38, 8, 38, 0, 34)
          ..cubicTo(-8, 38, -22, 38, -34, 46)
          ..cubicTo(-36, 30, -24, 16, 0, 19)
          ..close(),
        bart,
      );
    case Bart.spitz:
      c.form(Path()..addPolygon(const [Offset(-15, 46), Offset(15, 46), Offset(0, 80)], true), bart);
      c.strich(const Offset(-14, 26), const Offset(14, 26), 6, bart);
    case Bart.pinsel:
      c.block(const Rect.fromLTRB(-13, 22, 13, 30), bart, rund: 4);
    case Bart.kein:
  }
}

void _hut(Canvas c, Gast g) {
  final b = g.breit;
  switch (g.hut) {
    case Kopfputz.zylinder:
      c.block(Rect.fromLTRB(-38 * b, -132, 38 * b, -42), Bunt.frack, rund: 6, schatten: Bunt.frackDunkel);
      c.kasten(Rect.fromLTRB(-38 * b, -64, 38 * b, -48), Bunt.rot);
      c.block(Rect.fromLTRB(-62 * b, -50, 62 * b, -38), Bunt.frack, rund: 6, schatten: Bunt.frackDunkel);
    case Kopfputz.federhut:
      c.form(
        Path()
          ..moveTo(20, -66)
          ..cubicTo(40, -130, 96, -120, 92, -76)
          ..cubicTo(74, -92, 52, -84, 34, -56)
          ..close(),
        const Color(0xFFFFE9C9),
      );
      c.form(Path()..addOval(Rect.fromCenter(center: const Offset(0, -46), width: 150, height: 34)), const Color(0xFF8E2F55));
      c.form(Path()..addArc(Rect.fromCenter(center: const Offset(0, -50), width: 92, height: 66), math.pi, math.pi), const Color(0xFFA43B64));
    case Kopfputz.diadem:
      for (var i = -3; i <= 3; i++) {
        c.strich(Offset(i * 11.0, -40), Offset(i * 12.5, -56 + i.abs() * 4), 4, Bunt.gold);
        c.kreis(Offset(i * 12.5, -58 + i.abs() * 4), 4, i == 0 ? Bunt.rot : Bunt.goldHell);
      }
      c.strich(const Offset(-36, -39), const Offset(36, -39), 6, Bunt.gold);
    case Kopfputz.melone:
      c.form(Path()..addArc(Rect.fromCenter(center: const Offset(0, -42), width: 96, height: 92), math.pi, math.pi), Bunt.holzDunkel);
      c.block(const Rect.fromLTRB(-62, -48, 62, -37), Bunt.holzDunkel, rund: 6);
    case Kopfputz.haube:
      c.form(Path()..addArc(Rect.fromCenter(center: const Offset(0, -34), width: 118, height: 86), math.pi, math.pi), Bunt.weiss, schatten: Bunt.porzellanDunkel);
    case Kopfputz.kein:
  }
}

void schleife(Canvas c, Offset m, double dreh, double gross, Color f) => c.um(m, dreh, gross: gross, () {
  final d = dunkler(f, 0.35);
  for (final s in const [-1.0, 1.0]) {
    c.form(
      Path()
        ..moveTo(0, 0)
        ..cubicTo(s * 10, -6, s * 20, -15, s * 30, -13)
        ..quadraticBezierTo(s * 35, 0, s * 30, 13)
        ..cubicTo(s * 20, 15, s * 10, 6, 0, 0)
        ..close(),
      f,
      schatten: d,
      licht: const Offset(-3, -3),
    );
  }
  c.block(const Rect.fromLTRB(-7, -8, 7, 8), heller(f, 0.16), rund: 4, schatten: d);
});

/// Die Zimmer des Hauses.
enum Zimmer { salon, bibliothek, kueche, halle, schlaf, garten, keller, treppe }

const _waende = <Zimmer, (Color, Color, Color, Color)>{
  // Tapete, Muster, Täfelung, Boden
  Zimmer.salon: (Color(0xFF2F7F78), Color(0xFF3A918A), Color(0xFF1F5A58), Color(0xFFB06A3C)),
  Zimmer.bibliothek: (Color(0xFF7A3B32), Color(0xFF8B4840), Color(0xFF542622), Color(0xFF8A5432)),
  Zimmer.kueche: (Color(0xFFBFD6D3), Color(0xFFD6E6E2), Color(0xFF7FA9A8), Color(0xFFCF9C74)),
  Zimmer.halle: (Color(0xFF8C2F3F), Color(0xFF9E3C4C), Color(0xFF5E1D2C), Color(0xFFC9A27C)),
  Zimmer.schlaf: (Color(0xFF41518C), Color(0xFF4F609E), Color(0xFF2C3866), Color(0xFF7A5570)),
  Zimmer.garten: (Color(0xFF1E3B5C), Color(0xFF2A4C70), Color(0xFF1C4A3B), Color(0xFF2E6A4B)),
  Zimmer.keller: (Color(0xFF55505F), Color(0xFF625D6E), Color(0xFF3E3A48), Color(0xFF6D6472)),
  Zimmer.treppe: (Color(0xFFC08A3A), Color(0xFFCD9A4C), Color(0xFF8A5C22), Color(0xFF9A3440)),
};

Color bodenfarbe(Zimmer z) => _waende[z]!.$4;

/// Wand, Täfelung und Boden. [horizont] ist die Kante zwischen Wand und Boden.
void zimmer(Canvas c, Rect ganz, Zimmer z, {double horizont = 300, bool taefelung = true}) {
  final (wand, muster, tafel, boden) = _waende[z]!;
  c.kasten(ganz, wand);
  if (z == Zimmer.garten) {
    c.verlauf(Rect.fromLTRB(ganz.left, ganz.top, ganz.right, horizont), const [Color(0xFF16264A), Color(0xFF3C5C86)]);
    c.kreis(const Offset(318, 62), 30, const Color(0xFFFFF0C4));
    for (final (x, y) in const [(40.0, 40.0), (110.0, 86.0), (190.0, 34.0), (250.0, 110.0), (372.0, 132.0), (70.0, 140.0), (20.0, 190.0), (-60.0, 90.0), (450.0, 60.0), (210.0, -30.0), (90.0, -50.0), (330.0, -40.0)]) {
      c.kreis(Offset(x, y), 2.2, const Color(0xCCFFF6DA));
    }
    for (var x = ganz.left - 40; x < ganz.right + 40; x += 74) {
      c.ball(Offset(x + 20, horizont - 14), 46, const Color(0xFF1F4F42));
    }
  } else if (z == Zimmer.kueche) {
    for (var y = horizont - 40; y > ganz.top - 40; y -= 40) {
      for (var x = (ganz.left / 40).floor() * 40.0; x < ganz.right; x += 40) {
        c.kasten(Rect.fromLTWH(x + 1.5, y + 1.5, 37, 37), ((x + y) / 40).round() % 5 == 0 ? muster : heller(wand, 0.18), 3);
      }
    }
  } else if (z == Zimmer.keller) {
    var versatz = false;
    for (var y = horizont - 34; y > ganz.top - 34; y -= 34) {
      for (var x = (ganz.left / 76).floor() * 76.0 - (versatz ? 38 : 0); x < ganz.right; x += 76) {
        c.kasten(Rect.fromLTWH(x + 2, y + 2, 72, 30), muster, 5);
      }
      versatz = !versatz;
    }
  } else {
    // Gestreifte Tapete mit kleinen Rauten.
    for (var x = (ganz.left / 50).floor() * 50.0; x < ganz.right; x += 50) {
      c.kasten(Rect.fromLTRB(x, ganz.top, x + 25, horizont), muster);
      for (var y = horizont - 120; y > ganz.top - 20; y -= 56) {
        final m = Offset(x + 37.5, y);
        c.flaeche(Path()..addPolygon([m + const Offset(0, -9), m + const Offset(6, 0), m + const Offset(0, 9), m + const Offset(-6, 0)], true), muster);
      }
    }
  }
  if (taefelung && z != Zimmer.garten && z != Zimmer.keller && z != Zimmer.kueche) {
    c.kasten(Rect.fromLTRB(ganz.left, horizont - 78, ganz.right, horizont), tafel);
    c.kasten(Rect.fromLTRB(ganz.left, horizont - 84, ganz.right, horizont - 76), heller(tafel, 0.2));
    for (var x = (ganz.left / 80).floor() * 80.0; x < ganz.right; x += 80) {
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTRB(x + 10, horizont - 64, x + 70, horizont - 14), const Radius.circular(4)), stift(heller(tafel, 0.14), 3));
    }
  }
  c.kasten(Rect.fromLTRB(ganz.left, horizont, ganz.right, ganz.bottom), boden);
  c.kasten(Rect.fromLTRB(ganz.left, horizont, ganz.right, horizont + 7), dunkler(boden, 0.3));
  if (z != Zimmer.garten) {
    for (var i = -7; i <= 7; i++) {
      c.strich(Offset(200 + i * 62, horizont + 7), Offset(200 + i * 128, ganz.bottom + 20), 2, dunkler(boden, 0.13));
    }
  }
}

/// Ein Tisch von vorn mit Decke, die Kante liegt auf [y].
void tisch(Canvas c, Rect ganz, double y, {Color decke = Bunt.weiss, double links = -60, double rechts = 460}) {
  final d = dunkler(decke, 0.14);
  c.kasten(Rect.fromLTRB(links, y, rechts, ganz.bottom + 10), d);
  c.kasten(Rect.fromLTRB(links - 6, y - 12, rechts + 6, y + 10), decke, 5);
  for (var x = links; x < rechts; x += 44) {
    c.form(
      Path()
        ..moveTo(x, y + 8)
        ..lineTo(x + 44, y + 8)
        ..quadraticBezierTo(x + 22, y + 46, x, y + 8)
        ..close(),
      decke,
      schatten: d,
      licht: const Offset(-3, -3),
    );
  }
}

/// Eine silberne Haube. [m] ist die Mitte unten.
void haube(Canvas c, Offset m, double breit, {double dreh = 0}) => c.um(m, dreh, () {
  final r = breit / 2;
  c.form(
    Path()
      ..moveTo(-r, 0)
      ..cubicTo(-r, -r * 1.12, r, -r * 1.12, r, 0)
      ..close(),
    Bunt.silber,
    schatten: Bunt.silberDunkel,
    licht: Offset(-r * 0.26, -r * 0.06),
  );
  c.zug(Path()
    ..moveTo(-r * 0.66, -r * 0.28)
    ..quadraticBezierTo(-r * 0.56, -r * 0.62, -r * 0.24, -r * 0.72), r * 0.1, Bunt.silberHell);
  c.block(Rect.fromLTRB(-r * 1.1, -r * 0.1, r * 1.1, r * 0.08), Bunt.silber, rund: 5, schatten: Bunt.silberDunkel);
  c.ball(Offset(0, -r * 0.93), r * 0.15, Bunt.gold, schatten: Bunt.goldDunkel);
});

/// Ein ovales Tablett von der Seite. [m] ist die Mitte.
void tablett(Canvas c, Offset m, double breit, {double dreh = 0}) => c.um(m, dreh, () {
  c.block(Rect.fromCenter(center: const Offset(0, 4), width: breit, height: 15), Bunt.silber, rund: 8, schatten: Bunt.silberDunkel, licht: const Offset(-3, -5));
  c.strich(Offset(-breit * 0.38, 0), Offset(breit * 0.1, 0), 2.6, Bunt.silberHell);
});

/// Eine Tasse von der Seite, [m] ist die Mitte unten.
void tasse(Canvas c, Offset m, double gross, {double dreh = 0, Color farbe = Bunt.porzellan, Color rand = Bunt.blau, bool unter = false}) => c.um(m, dreh, gross: gross, () {
  if (unter) c.block(const Rect.fromLTRB(-34, -5, 34, 3), farbe, rund: 4, schatten: Bunt.porzellanDunkel);
  c.drawCircle(const Offset(24, -24), 9, stift(dunkler(farbe, 0.1), 5));
  final p = Path()
    ..moveTo(-24, -42)
    ..lineTo(24, -42)
    ..cubicTo(24, -16, 14, -4, 9, -3)
    ..lineTo(-9, -3)
    ..cubicTo(-14, -4, -24, -16, -24, -42)
    ..close();
  c.form(p, farbe, schatten: Bunt.porzellanDunkel);
  c.save();
  c.clipPath(p);
  c.kasten(const Rect.fromLTRB(-30, -36, 30, -30), rand);
  c.restore();
});

/// Eine bauchige Vase, [m] ist die Mitte unten.
void vase(Canvas c, Offset m, double gross, {double dreh = 0, Color farbe = Bunt.blau, bool blumen = true}) => c.um(m, dreh, gross: gross, () {
  if (blumen) {
    for (final (x, y, f) in const [(-22.0, -122.0, Bunt.rot), (20.0, -126.0, Bunt.gold), (0.0, -142.0, Bunt.rosa)]) {
      c.strich(const Offset(0, -84), Offset(x, y), 4, Bunt.gruen);
      c.ball(Offset(x, y), 13, f);
      c.kreis(Offset(x, y), 4, heller(f, 0.6));
    }
  }
  final p = Path()
    ..moveTo(-16, -92)
    ..lineTo(16, -92)
    ..cubicTo(10, -76, 12, -70, 26, -58)
    ..cubicTo(44, -40, 30, -8, 16, 0)
    ..lineTo(-16, 0)
    ..cubicTo(-30, -8, -44, -40, -26, -58)
    ..cubicTo(-12, -70, -10, -76, -16, -92)
    ..close();
  c.form(p, Bunt.porzellan, schatten: Bunt.porzellanDunkel);
  c.save();
  c.clipPath(p);
  c.kasten(const Rect.fromLTRB(-50, -48, 50, -40), farbe);
  c.kasten(const Rect.fromLTRB(-50, -14, 50, -8), farbe);
  for (var i = -2; i <= 2; i++) {
    c.kreis(Offset(i * 16.0, -27), 6, farbe);
  }
  c.restore();
});

/// Alles in Scherben, [seit] in Sekunden.
void scherben(Canvas c, Offset m, double seit, Color f, [int saat = 3]) {
  final r = math.Random(saat);
  for (var i = 0; i < 9; i++) {
    final w = math.pi * (1.1 + 0.8 * r.nextDouble()), v = 120 + r.nextDouble() * 160, x = math.cos(w) * v * seit, y = math.sin(w) * v * seit + 420 * seit * seit, dreh = r.nextDouble() * 6 + seit * 8;
    c.um(m + Offset(x, math.min(y, 6)), y > 6 ? r.nextDouble() * 6 : dreh, () => c.form(Path()..addPolygon([const Offset(-9, 6), Offset(0, -10 - r.nextDouble() * 6), const Offset(10, 4)], true), f, licht: const Offset(-3, -2)));
  }
}

/// Ein Bild mit schwerem Rahmen an der Wand.
void rahmen(Canvas c, Rect r, void Function() bild) {
  c.block(r.inflate(11), Bunt.gold, rund: 4, schatten: Bunt.goldDunkel);
  c.save();
  c.clipRect(r);
  bild();
  c.restore();
  c.drawRect(r, stift(Bunt.goldDunkel, 2.5, rund: false));
}

final _saetze = <(String, double, int, double), TextPainter>{};

/// Kurze Worte auf der Bühne, mittig um [m]. Passt sich in [breit] ein.
void schrift(Canvas c, String text, Offset m, double gross, Color f, {double breit = 360, bool plakat = false}) {
  if (text.isEmpty) return;
  gross = gross.roundToDouble();
  if (_saetze.length > 80) _saetze.clear();
  final p = _saetze.putIfAbsent((text, plakat ? -gross : gross, f.toARGB32(), breit), () {
    TextPainter bei(double g) => TextPainter(
      text: TextSpan(text: text, style: (plakat ? MRohSchrift.titel : MDruckSchrift.text).copyWith(fontSize: g, height: 1.05, color: f, shadows: const [])),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
      maxLines: 2,
    )..layout(maxWidth: breit);
    var p = bei(gross);
    for (var g = gross * 0.92; (p.didExceedMaxLines || p.computeLineMetrics().length > 1 && (plakat || breit < 100)) && g > gross * 0.45; g *= 0.92) {
      p = bei(g);
    }
    return p;
  });
  p.paint(c, m - Offset(p.width / 2, p.height / 2));
}
