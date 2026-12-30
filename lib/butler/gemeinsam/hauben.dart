import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../aufgabe.dart' show hoppla, misch, schwing, weich;
import '../bilder.dart';
import '../pinsel.dart';

/// Ein Teller unter einer silbernen Haube. [auf] geht von null (zu) nach eins (offen), darunter liegt, was jemand geschafft hat:
/// ein Törtchen, eins mit Krone oder Scherben. [m] ist die Mitte des Tellers, eins ist rund 200 breit.
void maleHaubenplatz(Canvas c, Offset m, {double gross = 1, double auf = 0, bool? gut, bool krone = false, required Color farbe, double t = 0}) => c.um(m, 0, gross: gross, () {
  final u = weich(auf), da = hoppla((auf - 0.35) * 1.6);
  c.boden(const Offset(0, 22), 214, 0.16);
  tablett(c, const Offset(0, 6), 206);
  if (gut == true) {
    if (auf > 0.3) c.schein(const Offset(0, -46), 110 * da, const Color(0x55FFE28A));
    c.um(const Offset(0, 0), 0, gross: misch(0.86, 1, da), () => _toertchen(c, krone));
    if (auf > 0.6) {
      for (final (i, (x, y)) in const [(-70.0, -72.0), (74.0, -58.0), (-54.0, -26.0), (56.0, -104.0)].indexed) {
        c.funkel(Offset(x, y), 11 * da * (0.75 + 0.25 * schwing(t + i * 0.3, 0.9)), Bunt.goldHell);
      }
    }
  } else if (gut == false) {
    _scherben(c, da);
  }
  c.um(Offset(misch(0, 62, u), misch(0, -118, u)), misch(0, 0.42, u), () {
    haube(c, Offset.zero, 176);
    // Woran man seine eigene erkennt.
    c.ball(const Offset(0, -82), 15, farbe);
    schleife(c, const Offset(0, -58), 0, 0.9, farbe);
  });
});

void _toertchen(Canvas c, bool krone) {
  c.block(const Rect.fromLTRB(-44, -34, 44, 2), const Color(0xFFD99A5B), rund: 8);
  for (var x = -36.0; x <= 36; x += 12) {
    c.strich(Offset(x, -28), Offset(x * 0.94, -2), 2.4, const Color(0xFFB0733B));
  }
  final p = Path()..moveTo(-50, -34);
  p.cubicTo(-56, -62, -30, -60, -28, -70);
  p.cubicTo(-22, -92, 22, -92, 28, -70);
  p.cubicTo(30, -60, 56, -62, 50, -34);
  c.form(p..close(), Bunt.weiss, schatten: Bunt.porzellanDunkel);
  if (krone) {
    c.form(Path()..addPolygon(const [Offset(-26, -84), Offset(-32, -120), Offset(-13, -102), Offset(0, -128), Offset(13, -102), Offset(32, -120), Offset(26, -84)], true), Bunt.gold, schatten: Bunt.goldDunkel);
    for (final (x, y) in const [(-32.0, -122.0), (0.0, -130.0), (32.0, -122.0)]) {
      c.ball(Offset(x, y), 6, Bunt.rot);
    }
  } else {
    c.ball(const Offset(0, -90), 13, Bunt.rot);
    c.zug(Path()
      ..moveTo(0, -100)
      ..quadraticBezierTo(4, -116, 16, -118), 3.4, Bunt.gruen);
  }
}

void _scherben(Canvas c, double da) {
  c.oval(Rect.fromCenter(center: const Offset(4, -1), width: 118 * misch(0.7, 1, da), height: 13), const Color(0xFF6B4A8E));
  for (final (x, y, d, g) in const [(-52.0, -12.0, -0.5, 1.0), (-18.0, -20.0, 0.25, 1.25), (20.0, -14.0, 1.1, 0.95), (52.0, -10.0, 0.1, 0.8), (-34.0, -4.0, 2.0, 0.6)]) {
    c.um(Offset(x * misch(0.6, 1, da), y - math.sin(math.min(1, da) * math.pi) * 18), d * da, gross: g, () {
      c.form(Path()..addPolygon(const [Offset(-20, 12), Offset(-12, -20), Offset(6, -26), Offset(22, 10)], true), Bunt.porzellan, schatten: Bunt.porzellanDunkel);
      c.strich(const Offset(-10, -12), const Offset(8, -17), 4, Bunt.blau);
    });
  }
}

/// Die eigene Haube, die aufgeht, sobald [auf] gilt.
class Haubenbild extends StatelessWidget {
  const Haubenbild({super.key, required this.farbe, this.auf = false, this.gut, this.krone = false, this.nach = Duration.zero, this.breite = 260});
  final Color farbe;
  final bool auf, krone;
  final bool? gut;

  /// So lange bleibt sie noch zu.
  final Duration nach;
  final double breite;

  static const _dauer = Duration(milliseconds: 620);

  @override
  Widget build(BuildContext context) {
    if (!auf || MediaQuery.disableAnimationsOf(context)) return _bild(auf ? 1 : 0);
    final ganz = nach + _dauer, ab = nach.inMilliseconds / ganz.inMilliseconds;
    return TweenAnimationBuilder<double>(tween: Tween(begin: 0, end: 1), duration: ganz, builder: (_, t, _) => _bild(ab >= 1 ? 1 : ((t - ab) / (1 - ab)).clamp(0, 1)));
  }

  Widget _bild(double wie) => CustomPaint(size: Size(breite, breite * 0.92), painter: _Haubenmaler(wie, gut, krone, farbe));
}

class _Haubenmaler extends CustomPainter {
  const _Haubenmaler(this.auf, this.gut, this.krone, this.farbe);
  final double auf;
  final bool? gut;
  final bool krone;
  final Color farbe;

  @override
  void paint(Canvas c, Size s) => maleHaubenplatz(c, Offset(s.width * 0.46, s.height * 0.86), gross: s.width / 280, auf: auf, gut: gut, krone: krone, farbe: farbe);

  @override
  bool shouldRepaint(_Haubenmaler alt) => alt.auf != auf || alt.gut != gut || alt.krone != krone || alt.farbe != farbe;
}

/// Ein Zimmer als kleines Bild mit seiner Glocke, für die Bestellung.
void maleZimmerkarte(Canvas c, Rect r, int welches) {
  zimmer(c, r, Zimmer.values[welches], horizont: r.bottom - 62);
  gast(c, gaeste[welches], Offset(128, r.bottom - 122), gross: 0.72, miene: Miene.streng, blick: 0.7);
  tisch(c, r, r.bottom - 34, links: 40, rechts: 360);
  haube(c, Offset(262, r.bottom - 46), 124);
}

/// Eine Zimmerkarte, die ausfüllt, was sie bekommt.
class Zimmerbild extends StatelessWidget {
  const Zimmerbild(this.zimmer, {super.key, required this.beschreibung});
  final int zimmer;
  final String beschreibung;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (_, box) => Butlerbild(malt: (c, r) => maleZimmerkarte(c, r, zimmer), hoehe: 400 * box.maxHeight / box.maxWidth, rund: 18, beschreibung: beschreibung));
}
