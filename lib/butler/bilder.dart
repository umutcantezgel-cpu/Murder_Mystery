import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'aufgabe.dart';
import 'pinsel.dart';

/// Ein stehendes Bild aus dem Malkasten: Maße wie auf der Bühne, 400 breit.
class Butlerbild extends StatelessWidget {
  const Butlerbild({super.key, required this.malt, this.hoehe = 210, this.rund = 8, required this.beschreibung});
  final void Function(Canvas c, Rect ganz) malt;

  /// In Bühnenmaßen.
  final double hoehe, rund;
  final String beschreibung;

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: beschreibung,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(rund),
      child: RepaintBoundary(child: AspectRatio(aspectRatio: 400 / hoehe, child: CustomPaint(painter: _Bild(malt, hoehe), isComplex: true))),
    ),
  );
}

class _Bild extends CustomPainter {
  const _Bild(this.malt, this.hoehe);
  final void Function(Canvas, Rect) malt;
  final double hoehe;

  @override
  void paint(Canvas c, Size s) {
    c.clipRect(Offset.zero & s);
    c.scale(s.width / 400);
    malt(c, Rect.fromLTWH(0, 0, 400, hoehe));
  }

  @override
  bool shouldRepaint(_Bild alt) => alt.malt != malt || alt.hoehe != hoehe;
}

/// Der Butler, den man selbst spielt: von vorn, Tablett in der Hand.
void _butler(Canvas c, Offset m, double gross, {Miene miene = Miene.ruhig, double blick = 0}) {
  gast(c, stiller, m, gross: gross, miene: miene, blick: blick, haar: true);
}

/// Oben auf der Startseite: Die Gesellschaft wartet, und mitten hinein ragt eine Hand mit Tablett.
void maleEmpfang(Canvas c, Rect r) {
  zimmer(c, r, Zimmer.salon, horizont: r.bottom - 34);
  for (final (i, (x, y, g)) in const [(24.0, 118.0, 0.62), (98.0, 100.0, 0.66), (302.0, 100.0, 0.66), (376.0, 120.0, 0.62)].indexed) {
    gast(c, gaeste[const [7, 0, 3, 6][i]], Offset(x, y), gross: g, miene: const [Miene.schreck, Miene.streng, Miene.froh, Miene.froh][i], blick: x < 200 ? 0.8 : -0.8);
  }
  gast(c, gaeste[1], const Offset(166, 126), gross: 0.62, miene: Miene.streng, blick: 0.6);
  handschuh(c, const Offset(242, 164), Haltung.flach, gross: 0.95, arm: 200);
  tablett(c, const Offset(242, 118), 170, dreh: -0.09);
  tasse(c, const Offset(196, 121), 0.8, dreh: -0.12, rand: Bunt.rot);
  tasse(c, const Offset(240, 117), 0.8, dreh: -0.09);
  tasse(c, const Offset(290, 104), 0.8, dreh: 0.35, rand: Bunt.gold);
  for (var i = 0; i < 3; i++) {
    c.oval(Rect.fromCenter(center: Offset(300 + i * 8, 82 - i * 9), width: 6, height: 9), const Color(0xFFB96A2C));
  }
  // Drei Glocken am Draht.
  c.strich(const Offset(0, 14), const Offset(400, 14), 3, Bunt.goldDunkel);
  for (final (x, w) in const [(60.0, 0.4), (200.0, -0.1), (340.0, -0.4)]) {
    c.um(Offset(x, 14), w, () {
      c.ball(Offset(-w * 8, 31), 4, Bunt.goldDunkel);
      c.form(
        Path()
          ..moveTo(-5, 4)
          ..cubicTo(-11, 9, -10, 22, -17, 29)
          ..lineTo(17, 29)
          ..cubicTo(10, 22, 11, 9, 5, 4)
          ..close(),
        Bunt.gold,
        schatten: Bunt.goldDunkel,
        licht: const Offset(-4, -3),
      );
    });
  }
}

/// Wer heute klingelt.
void maleWirt(Canvas c, Rect r, Gast wirt, int nr, {Miene miene = Miene.ruhig}) {
  zimmer(c, r, Zimmer.values[nr % Zimmer.values.length], horizont: r.bottom - 30);
  c.schein(Offset(200, r.center.dy), 190, const Color(0x44FFF1C8));
  gast(c, wirt, Offset(200, r.height * 0.56), gross: 0.98, miene: miene);
}

/// Der Augenblick am Ende jedes Abends: ein Finger, ein Butler, und irgendwer ist empört.
void maleAnklage(Canvas c, Rect r, Gast wirt, int nr, {required bool gut}) {
  zimmer(c, r, Zimmer.values[nr % Zimmer.values.length], horizont: r.bottom - 30);
  if (!gut) {
    gast(c, wirt, Offset(262, r.height * 0.54), gross: 0.82, miene: Miene.schreck, blick: -0.8);
    _butler(c, Offset(110, r.height * 0.6), 0.78, miene: Miene.ruhig, blick: 0.7);
    for (var i = 0; i < 3; i++) {
      scherben(c, Offset(170 + i * 34, r.bottom - 16), 0.4 + i * 0.1, [Bunt.porzellan, Bunt.blau, Bunt.rosa][i], i + 2);
    }
    return;
  }
  _butler(c, Offset(94, r.height * 0.56), 0.86, miene: Miene.schreck, blick: 0.9);
  final selbst = identical(wirt, inspektor);
  gast(c, inspektor, Offset(selbst ? 272 : 318, r.height * 0.52), gross: 0.88, miene: selbst ? Miene.froh : Miene.streng, blick: -0.9);
  if (!selbst) {
    c.um(Offset(222, r.height * 0.74), -math.pi / 2, () => handschuh(c, Offset.zero, Haltung.zeig, gross: 0.92, arm: 130));
    for (var i = 0; i < 5; i++) {
      final w = math.pi * (0.72 + i * 0.14), m = Offset(172, r.height * 0.74);
      c.strich(m + Offset(math.cos(w) * 22, math.sin(w) * 22), m + Offset(math.cos(w) * 38, math.sin(w) * 38), 4.5, Bunt.goldHell);
    }
  }
}

/// Was auf dem Kaminsims steht, wenn alles wieder da ist: elf Dinge in der Reihenfolge der Abende.
void maleFundstueck(Canvas c, int nr, Offset m, double g) => c.um(m, 0, gross: g, () {
  switch (nr) {
    case 0:
      // Die Teekanne mit der goldenen Naht.
      c.drawArc(const Rect.fromLTRB(16, -30, 44, 0), -1.4, 2.9, false, stift(Bunt.porzellanDunkel, 6));
      c.zug(
        Path()
          ..moveTo(-20, -10)
          ..quadraticBezierTo(-36, -14, -40, -32),
        8,
        Bunt.porzellan,
      );
      c.form(Path()..addOval(const Rect.fromLTRB(-26, -38, 26, 2)), Bunt.porzellan, schatten: Bunt.porzellanDunkel);
      c.ball(const Offset(0, -42), 5, Bunt.blau);
      c.zug(
        Path()
          ..moveTo(-8, -37)
          ..lineTo(-2, -26)
          ..lineTo(-9, -17)
          ..lineTo(2, -4),
        3,
        Bunt.gold,
      );
    case 1:
      c.block(const Rect.fromLTRB(-24, -24, 24, 0), Bunt.holzHell, rund: 3);
      c.um(const Offset(-24, -24), -0.9, () => c.block(const Rect.fromLTRB(0, -6, 48, 0), Bunt.holz, rund: 2));
      c.ball(const Offset(6, -34), 5, const Color(0xFFF2C6A4));
      c.form(Path()..addPolygon(const [Offset(6, -30), Offset(16, -16), Offset(-4, -16)], true), Bunt.rosa);
      c.strich(const Offset(24, -12), const Offset(34, -12), 4, Bunt.silberDunkel);
    case 2:
      c.form(
        Path()
          ..moveTo(-24, -26)
          ..quadraticBezierTo(-10, -8, 18, -9)
          ..quadraticBezierTo(28, -6, 26, 0)
          ..lineTo(0, 0)
          ..quadraticBezierTo(-14, -4, -18, -12)
          ..lineTo(-18, 0)
          ..lineTo(-24, 0)
          ..close(),
        Bunt.weiss,
        schatten: Bunt.porzellanDunkel,
      );
      c.ball(const Offset(14, -11), 4, Bunt.rosa);
    case 3:
      c.um(const Offset(0, -26), 0.3, () {
        c.form(Path()..addPolygon(const [Offset(0, -26), Offset(19, 0), Offset(0, 28), Offset(-19, 0)], true), Bunt.rot);
        c.flaeche(Path()..addPolygon(const [Offset(0, 0), Offset(19, 0), Offset(0, 28)], true), Bunt.goldHell);
        c.block(const Rect.fromLTRB(-13, -9, -2, 2), Bunt.blau, rund: 2);
      });
    case 4:
      c.drawCircle(const Offset(-14, -14), 11, stift(Bunt.goldDunkel, 4));
      c.drawCircle(const Offset(14, -14), 11, stift(Bunt.goldDunkel, 4));
      c.strich(const Offset(-3, -16), const Offset(3, -16), 4, Bunt.goldDunkel);
      c.strich(const Offset(-25, -16), const Offset(-30, -4), 4, Bunt.goldDunkel);
      c.strich(const Offset(25, -16), const Offset(30, -4), 4, Bunt.goldDunkel);
    case 5:
      for (var i = 0; i < 7; i++) {
        c.um(Offset.zero, (i - 3) * 0.36, () => c.form(Path()..addOval(const Rect.fromLTRB(-7, -46, 7, -10)), i.isEven ? Bunt.rosa : const Color(0xFFB79AE0)));
      }
      c.ball(const Offset(0, -2), 5, Bunt.gold);
    case 6:
      c.block(const Rect.fromLTRB(-3, -64, 3, -30), Bunt.holzDunkel, rund: 2);
      c.form(
        Path()
          ..addOval(const Rect.fromLTRB(-14, -44, 14, -20))
          ..addOval(const Rect.fromLTRB(-18, -26, 18, 0)),
        const Color(0xFFB9622E),
      );
      for (var i = 0; i < 4; i++) {
        c.strich(Offset(-3.0 + i * 2, -62), Offset(-3.0 + i * 2, -8), 1, Bunt.goldHell);
      }
    case 7:
      c.drawArc(const Rect.fromLTRB(-24, -52, 24, -4), -1.2, 3.4, false, stift(Bunt.goldDunkel, 4));
      c.ball(const Offset(0, -28), 19, const Color(0xFF4A8FC0));
      c.flaeche(
        Path()
          ..addOval(const Rect.fromLTRB(-11, -40, 3, -26))
          ..addOval(const Rect.fromLTRB(-4, -30, 9, -15)),
        const Color(0xFF6DAA5C),
      );
      c.block(const Rect.fromLTRB(-15, -5, 15, 0), Bunt.holz, rund: 2);
    case 8:
      for (final q in const [-1.0, 1.0]) {
        c.ball(Offset(q * 13, -46), 7, const Color(0xFFB98452));
        c.ball(Offset(q * 14, -4), 8, const Color(0xFFB98452));
      }
      c.form(Path()..addOval(const Rect.fromLTRB(-17, -30, 17, 0)), const Color(0xFFB98452));
      c.ball(const Offset(0, -35), 16, const Color(0xFFC79464));
      c.oval(const Rect.fromLTRB(-7, -35, 7, -24), const Color(0xFFE8CFA8));
      c.kreis(const Offset(0, -33), 2.6, Bunt.tinte);
      for (final q in const [-1.0, 1.0]) {
        c.kreis(Offset(q * 6, -40), 2, Bunt.tinte);
      }
    case 9:
      c.drawCircle(const Offset(0, -44), 6, stift(Bunt.goldDunkel, 3));
      c.ball(const Offset(0, -20), 20, Bunt.gold);
      c.kreis(const Offset(0, -20), 15, Bunt.weiss);
      c.strich(const Offset(0, -20), const Offset(0, -31), 3, Bunt.tinte);
      c.strich(const Offset(0, -20), const Offset(8, -16), 3, Bunt.tinte);
    case _:
      c.um(const Offset(0, -2), 0.16, () {
        c.strich(Offset.zero, const Offset(0, -56), 4, Bunt.holz);
        c.form(Path()..addPolygon(const [Offset(0, -56), Offset(10, -10), Offset(-10, -10)], true), Bunt.frack);
        for (final (x, y, f) in const [(-3.0, -20.0, Bunt.rot), (4.0, -28.0, Bunt.gold), (-1.0, -38.0, Bunt.gruen)]) {
          c.block(Rect.fromCenter(center: Offset(x, y), width: 7, height: 7), f, rund: 1);
        }
        c.drawArc(const Rect.fromLTRB(-12, -6, 0, 6), 0, math.pi, false, stift(Bunt.holz, 4));
      });
  }
});

/// Der Kaminsims mit allem, was in den ersten [bis] Abenden verschwand und wiederkam.
void maleSims(Canvas c, Rect r, int bis) {
  zimmer(c, r, Zimmer.bibliothek, horizont: r.bottom + 60, taefelung: false);
  final y = r.bottom - 22;
  c.block(Rect.fromLTRB(-10, y, 410, y + 14), Bunt.weiss, rund: 3, schatten: Bunt.porzellanDunkel);
  c.kasten(Rect.fromLTRB(20, y + 14, 380, r.bottom), const Color(0xFFCFC3D8));
  const n = 11;
  for (var i = 0; i < n; i++) {
    final x = 24.0 + i * 35.2;
    if (i < bis) {
      maleFundstueck(c, i, Offset(x, y), 0.62);
    } else {
      // Was noch fehlt, hat im Staub seinen Abdruck hinterlassen.
      c.oval(Rect.fromCenter(center: Offset(x, y + 2), width: 24, height: 5), const Color(0x55140A24));
    }
  }
}

/// Mitternacht: Der Finger zeigt auf den Richtigen, und alle klatschen.
void maleSchluss(Canvas c, Rect r) {
  zimmer(c, r, Zimmer.halle, horizont: r.bottom - 26);
  c.schein(Offset(96, r.height * 0.45), 150, const Color(0x77FFE9A8));
  for (final (i, x) in const [226.0, 282.0, 338.0, 392.0].indexed) {
    gast(c, gaeste[const [2, 5, 4, 7][i]], Offset(x, 84), gross: 0.44, miene: Miene.froh, blick: -0.8);
  }
  gast(c, gaeste[0], Offset(246, r.height * 0.62), gross: 0.56, miene: Miene.froh, blick: -0.8);
  gast(c, gaeste[1], Offset(322, r.height * 0.64), gross: 0.56, miene: Miene.froh, blick: -0.8);
  maleFundstueck(c, 8, Offset(368, r.bottom - 14), 0.82);
  // Vorn sitzt er, zum ersten Mal in vierzig Jahren.
  c.block(Rect.fromLTRB(44, r.height * 0.3, 148, r.bottom), const Color(0xFF9B3A5E), rund: 26);
  gast(c, stiller, Offset(96, r.height * 0.5), gross: 0.74, miene: Miene.froh, blick: 0.2);
  tablett(c, Offset(176, r.height * 0.82), 84);
  tasse(c, Offset(176, r.height * 0.82), 0.8, rand: Bunt.rot);
  for (var i = 0; i < 12; i++) {
    final x = (i * 73.0) % 400, y = 12 + (i * 41.0) % 90;
    c.um(Offset(x, y), i * 1.3, () => c.kasten(const Rect.fromLTRB(-5, -3, 5, 3), [Bunt.goldHell, Bunt.rosa, Bunt.weiss][i % 3], 1));
  }
}

/// Zwischen zwei Klingeln beim Duell: Punkte, Glocke, was eben geschah. Jede Hälfte sieht sich selbst zuerst.
void maleDuellbrett(Canvas c, Rect ganz, {required List<int> punkte, required List<int>? zuletzt, required List<String> namen, required int ich, required int ziel, required String satz, required String zimmername, required double t}) {
  const farben = [Color(0xFFB04870), Color(0xFF2F7F78)];
  c.kasten(ganz, farben[ich]);
  for (var x = (ganz.left / 50).floor() * 50.0; x < ganz.right; x += 50) {
    c.kasten(Rect.fromLTRB(x, ganz.top, x + 25, ganz.bottom), dunkler(farben[ich], 0.1));
  }
  final hopp = zuletzt != null && zuletzt[ich] > 0 ? hoppla(t * 2) : 1.0, er = 1 - ich;
  schrift(c, namen[ich], const Offset(200, 6), 30, Bunt.weiss, breit: 380, plakat: true);
  c.um(const Offset(128, 104), 0, gross: 0.7 + hopp * 0.3, () => schrift(c, '${punkte[ich]}', Offset.zero, 130, Bunt.goldHell, breit: 200, plakat: true));
  schrift(c, ':', const Offset(212, 100), 80, Bunt.weiss, breit: 60, plakat: true);
  schrift(c, '${punkte[er]}', const Offset(280, 110), 84, const Color(0xCCFFFFFF), breit: 140, plakat: true);
  // Der Weg bis zum Sieg, für beide.
  for (var p = 0; p < 2; p++) {
    final wer = p == 0 ? ich : er, y = 186.0 + p * 20;
    c.kasten(Rect.fromLTRB(40, y, 360, y + 13), const Color(0x55140A24), 7);
    c.kasten(Rect.fromLTRB(40, y, 40 + 320 * math.max(0.04, math.min(1, punkte[wer] / ziel)), y + 13), p == 0 ? Bunt.goldHell : const Color(0xAAFFFFFF), 7);
  }
  if (satz.isNotEmpty) schrift(c, satz, const Offset(200, 244), 27, Bunt.weiss, breit: 370);
  final w = schwing(t, 3.4) * 0.4 * math.max(0.3, 1 - t * 0.4);
  c.schein(const Offset(200, 318), 90, const Color(0x88FFE28A));
  c.um(const Offset(200, 280), w, () {
    c.ball(Offset(w * -20, 74), 9, Bunt.goldDunkel);
    c.form(
      Path()
        ..moveTo(-12, 6)
        ..cubicTo(-28, 16, -24, 52, -42, 68)
        ..lineTo(42, 68)
        ..cubicTo(24, 52, 28, 16, 12, 6)
        ..close(),
      Bunt.gold,
      schatten: Bunt.goldDunkel,
    );
  });
  c.kasten(Rect.fromCenter(center: const Offset(200, 384), width: 220, height: 34), const Color(0xFFE9D9B4), 6);
  schrift(c, zimmername, const Offset(200, 384), 22, Bunt.tinte, breit: 210);
}
