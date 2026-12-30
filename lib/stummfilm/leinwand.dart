import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../ohrenzeuge/band.dart' show Satz;
import '../stil/stil.dart';
import 'filmbild.dart';
import 'kulissen.dart' show buehne;
import 'vorstellung.dart';

/// Die Leinwand mit dem Film. [uhr] meldet sich sechzehnmal in der Sekunde, wie der Projektor.
class Leinwand extends StatelessWidget {
  const Leinwand({super.key, required this.v, required this.bild, required this.uhr});
  final Vorstellung v;
  final Filmbild? bild;
  final Listenable uhr;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: const BorderRadius.all(Radius.circular(10)),
        child: RepaintBoundary(child: CustomPaint(size: Size.infinite, painter: _Film(v, bild, uhr))),
      );
}

class _Film extends CustomPainter {
  _Film(this.v, this.bild, Listenable uhr) : super(repaint: uhr);
  final Vorstellung v;
  final Filmbild? bild;

  @override
  void paint(Canvas c, Size g) {
    final b = bild, w = v.werk;
    c.drawRect(Offset.zero & g, Paint()..color = const Color(0xFF0A0708));
    if (b == null || w == null) return;
    // Der Film wackelt im Fenster, nie ganz ruhig.
    final z = math.Random((v.zeit * 16).floor());
    final mass = math.max(g.width / buehne.width, g.height / buehne.height);
    c.save();
    c.translate(g.width / 2 + (z.nextDouble() - 0.5) * 1.1, g.height / 2 + (z.nextDouble() - 0.5) * 1.3);
    c.scale(mass);
    c.translate(-buehne.width / 2, -buehne.height / 2);
    b.male(c, math.max(0.02, v.filmschlag), sekunde: v.zeit);
    if (w.brand > 0) _brand(c, w.brand);
    c.restore();
  }

  /// Das Bild wellt sich, wird braun, reißt auf und ist weiß.
  void _brand(Canvas c, double t) {
    final z = math.Random(5), m = const Offset(214, 138), r = 26 + 330 * math.pow(t, 1.7).toDouble();
    Path fleck(double um) {
      final p = Path();
      for (var i = 0; i <= 26; i++) {
        final a = i * 2 * math.pi / 26, l = um * (0.82 + 0.3 * (i == 26 ? _zacke(5) : z.nextDouble()));
        final o = m + Offset(math.cos(a) * l * 1.2, math.sin(a) * l);
        i == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
      }
      return p..close();
    }

    c.drawPath(fleck(r * 1.22), Paint()..color = const Color(0xCC3A1A08));
    c.drawPath(fleck(r * 1.06), Paint()..color = const Color(0xFF8A3F10));
    c.drawPath(fleck(r * 0.94), Paint()..color = const Color(0xFFF0A040));
    c.drawPath(fleck(r * 0.84), Paint()..color = const Color(0xFFFFF7E2));
  }

  static double _zacke(int saat) => math.Random(saat).nextDouble();

  @override
  bool shouldRepaint(_Film alt) => alt.v != v || alt.bild != bild;
}

/// Der Zwischentitel: weiße Schrift auf Schwarz, mit einem Rahmen, der nicht enden will.
class Zwischentitel extends StatelessWidget {
  const Zwischentitel({super.key, required this.text, this.oben});
  final Satz text;
  final String? oben;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) {
          final g = box.maxWidth, s = MSchrift.von(context);
          return ClipRRect(
            borderRadius: const BorderRadius.all(Radius.circular(10)),
            child: ColoredBox(
              color: const Color(0xFF0C0908),
              child: CustomPaint(
                painter: const _Rahmen(),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: g * 0.13, vertical: g * 0.07),
                  child: Center(
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (oben case final o?) Padding(padding: EdgeInsets.only(bottom: g * 0.022), child: Text(o, textAlign: TextAlign.center, style: s.marke.copyWith(fontSize: (g * 0.026).clamp(13, 22), color: const Color(0xFFC9B68C)))),
                          Text(text.text, textAlign: TextAlign.center, style: s.kursiv.copyWith(fontSize: (g * 0.056).clamp(19, 46), height: 1.28, color: const Color(0xFFF4ECD6))),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      );
}

class _Rahmen extends CustomPainter {
  const _Rahmen();

  @override
  void paint(Canvas c, Size g) {
    final p = Paint()
      ..color = const Color(0xFFC9B68C)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.2, g.width * 0.0032);
    final a = g.shortestSide * 0.05, r = Rect.fromLTRB(a, a, g.width - a, g.height - a), e = g.shortestSide * 0.13;
    c.drawRect(r.deflate(a * 0.42), p..strokeWidth = p.strokeWidth * 0.55);
    p.strokeWidth = math.max(1.4, g.width * 0.004);
    c.drawPath(
        Path()
          ..moveTo(r.left + e, r.top)
          ..lineTo(r.right - e, r.top)
          ..arcToPoint(Offset(r.right, r.top + e), radius: Radius.circular(e), clockwise: false)
          ..lineTo(r.right, r.bottom - e)
          ..arcToPoint(Offset(r.right - e, r.bottom), radius: Radius.circular(e), clockwise: false)
          ..lineTo(r.left + e, r.bottom)
          ..arcToPoint(Offset(r.left, r.bottom - e), radius: Radius.circular(e), clockwise: false)
          ..lineTo(r.left, r.top + e)
          ..arcToPoint(Offset(r.left + e, r.top), radius: Radius.circular(e), clockwise: false),
        p);
    // In jeder Ecke eine Feder.
    for (final (x, y, sx, sy) in [(r.left, r.top, 1.0, 1.0), (r.right, r.top, -1.0, 1.0), (r.left, r.bottom, 1.0, -1.0), (r.right, r.bottom, -1.0, -1.0)]) {
      c.save();
      c.translate(x, y);
      c.scale(sx, sy);
      c.drawPath(
          Path()
            ..moveTo(e * 0.12, e * 0.12)
            ..quadraticBezierTo(e * 0.7, e * 0.16, e * 0.78, e * 0.78)
            ..quadraticBezierTo(e * 0.16, e * 0.7, e * 0.12, e * 0.12)
            ..moveTo(e * 0.12, e * 0.12)
            ..lineTo(e * 0.7, e * 0.7),
          p);
      c.restore();
    }
  }

  @override
  bool shouldRepaint(_Rahmen alt) => false;
}

/// Die Köpfe vor der Leinwand. Man sieht nur Hüte, aber man sieht alles.
class Saalreihe extends StatelessWidget {
  const Saalreihe({super.key, required this.v, required this.uhr, this.leer = false});
  final Vorstellung v;

  /// Beim Dreh sitzen nur drei Leute da.
  final bool leer;
  final Listenable uhr;

  @override
  Widget build(BuildContext context) => IgnorePointer(child: ExcludeSemantics(child: RepaintBoundary(child: CustomPaint(size: Size.infinite, painter: _Koepfe(v, uhr, leer)))));
}

class _Koepfe extends CustomPainter {
  _Koepfe(this.v, Listenable uhr, this.leer) : super(repaint: uhr);
  final Vorstellung v;
  final bool leer;

  @override
  void paint(Canvas c, Size g) {
    c.clipRect(Offset.zero & g);
    final n = math.max(6, (g.width / 74).round()), w = g.width / n, m = w / 74, z = math.Random(12);
    final seit = v.zeit - v.regungSeit, regt = seit < 2.6, hopp = (v.zeit - v.akzentSeit) < 0.34 ? math.sin((v.zeit - v.akzentSeit) / 0.34 * math.pi) : 0.0;
    final f = Paint()..color = const Color(0xFF0A0504);
    for (var i = -1; i <= n; i++) {
      final art = z.nextInt(7), eigen = z.nextDouble();
      if (leer && i != n ~/ 5 && i != n ~/ 5 + 1 && i != n * 3 ~/ 4) continue;
      final x = (i + 0.5 + (eigen - 0.5) * 0.24) * w;
      var y = g.height - (24 + eigen * 9) * m, dreh = 0.0;
      y -= hopp * 7 * m * (0.5 + eigen * 0.5);
      if (regt) {
        final t = v.zeit;
        switch (v.regung) {
          case Regung.lacht:
            y -= (math.sin(t * 17 + eigen * 6).abs()) * 6 * m;
            dreh = math.sin(t * 5 + eigen * 6) * 0.13;
          case Regung.staunt:
            y -= 6 * m * math.min(1, seit * 5) * math.max(0, 1 - seit / 1.6);
          case Regung.unruhig:
            dreh = math.sin(t * 2.4 + eigen * 9) * 0.3;
          case Regung.klatscht || Regung.still:
            break;
        }
      }
      c.save();
      c.translate(x, y);
      c.rotate(dreh);
      c.scale(m);
      _kopf(c, art, f);
      c.restore();
      if (regt && v.regung == Regung.klatscht) {
        // Hände über den Köpfen.
        final auf = math.sin(v.zeit * (15 + eigen * 5) + eigen * 6) * 4.5;
        for (final s in const [-1.0, 1.0]) {
          c.drawOval(Rect.fromCenter(center: Offset(x + s * (5 + auf) * m, y - (34 + eigen * 9) * m), width: 7 * m, height: 15 * m), f);
        }
      }
    }
    c.drawRect(Rect.fromLTWH(0, g.height - 5 * m, g.width, 6 * m), f);
  }

  void _kopf(Canvas c, int art, Paint f) {
    // Schultern und Sessellehne.
    c.drawRRect(RRect.fromRectAndCorners(const Rect.fromLTRB(-31, 15, 31, 80), topLeft: const Radius.circular(18), topRight: const Radius.circular(18)), f);
    c.drawRect(const Rect.fromLTRB(-7, 6, 7, 20), f);
    c.drawOval(const Rect.fromLTRB(-13, -18, 13, 14), f);
    switch (art) {
      case 0: // Melone
        c.drawOval(const Rect.fromLTRB(-22, -12, 22, -5), f);
        c.drawArc(const Rect.fromLTRB(-14, -29, 14, 8), math.pi, math.pi, true, f);
      case 1: // Glockenhut mit Schleife
        c.drawPath(
            Path()
              ..moveTo(-19, -1)
              ..cubicTo(-17, -32, 17, -32, 19, -1)
              ..close(),
            f);
        c.drawOval(const Rect.fromLTRB(12, -14, 25, -5), f);
      case 2: // Dutt
        c.drawCircle(const Offset(0, -22), 8, f);
      case 3: // Zylinder, zum Leidwesen der Reihe dahinter
        c.drawRect(const Rect.fromLTRB(-12, -42, 12, -9), f);
        c.drawOval(const Rect.fromLTRB(-20, -13, 20, -6), f);
      case 4: // Kappe
        c.drawArc(const Rect.fromLTRB(-16, -26, 16, 10), math.pi, math.pi, true, f);
      case 5: // Bubikopf
        c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-17, -20, 17, 13), const Radius.circular(13)), f);
      case 6: // Feder am Hut
        c.drawOval(const Rect.fromLTRB(-21, -14, 21, -6), f);
        c.drawArc(const Rect.fromLTRB(-13, -26, 13, 4), math.pi, math.pi, true, f);
        c.drawPath(
            Path()
              ..moveTo(8, -14)
              ..quadraticBezierTo(16, -40, 34, -42)
              ..quadraticBezierTo(30, -22, 11, -11)
              ..close(),
            f);
    }
  }

  @override
  bool shouldRepaint(_Koepfe alt) => alt.v != v;
}

/// Die Kurbel: ein Zeiger, der zeigt, ob der Film zu langsam oder zu schnell läuft.
class Kurbeluhr extends CustomPainter {
  Kurbeluhr(this.v, Listenable uhr, {required this.hell, required this.gruen, required this.rot}) : super(repaint: uhr);
  final Vorstellung v;
  final Color hell, gruen, rot;

  /// Winkel für eine Fahrt: eins steht senkrecht.
  static double winkel(double fahrt) => (math.log(fahrt.clamp(0.5, 2.0)) / math.ln2) * 1.25;

  @override
  void paint(Canvas c, Size g) {
    final r = math.min(g.width / 2, g.height * 0.94) - 4, m = Offset(g.width / 2, g.height - 5), feld = Rect.fromCircle(center: m, radius: r);
    Paint strich(Color f, double w) => Paint()
      ..color = f
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.butt;
    const oben = -math.pi / 2;
    c.drawArc(feld, oben - 1.25, 2.5, false, strich(hell.withValues(alpha: 0.28), 7));
    final a = winkel(0.86), b = winkel(1.17);
    c.drawArc(feld, oben + a, b - a, false, strich(gruen, 9));
    final w = v.werk, f = w == null || w.pos < 0 ? 1.0 : (w.steht ? 0.5 : w.fahrt), gut = f > 0.86 && f < 1.17, z = winkel(f);
    final spitze = m + Offset(math.sin(z), -math.cos(z)) * (r - 1);
    c.drawLine(m, spitze, strich(gut ? hell : rot, 3.4)..strokeCap = StrokeCap.round);
    c.drawCircle(m, 5, Paint()..color = gut ? hell : rot);
  }

  @override
  bool shouldRepaint(Kurbeluhr alt) => alt.v != v;
}

/// Die Stimmung im Saal als Reihe kleiner Lampen.
class Saallampen extends CustomPainter {
  Saallampen(this.v, Listenable uhr, {required this.an, required this.aus}) : super(repaint: uhr);
  final Vorstellung v;
  final Color an, aus;

  @override
  void paint(Canvas c, Size g) {
    const n = 8;
    final w = g.width / n, r = math.min(w * 0.36, g.height * 0.4), hell = v.publikum * n;
    for (var i = 0; i < n; i++) {
      final s = (hell - i).clamp(0.0, 1.0), m = Offset((i + 0.5) * w, g.height / 2);
      if (s > 0) c.drawCircle(m, r * 1.5, Paint()..color = an.withValues(alpha: 0.2 * s));
      c.drawCircle(m, r, Paint()..color = Color.lerp(aus, an, s)!);
    }
  }

  @override
  bool shouldRepaint(Saallampen alt) => alt.v != v;
}
