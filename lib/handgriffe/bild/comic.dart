import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../game/scene/figure_painter.dart';
import '../../stil/stil.dart' show MSchriftFamilie;
import '../comic_spiel.dart';
import 'geraet.dart' show maleHolz;
import 'stift.dart';

/// Wo die Seite und wo der Stapel liegt.
class Comicplan {
  Comicplan(this.frei, this.g, this.n) {
    hoch = g.height > g.width;
    final eng = frei.height < 32, oben = eng ? frei.top - 3.2 : frei.top + 0.5, unten = g.height * (hoch ? 0.785 : (eng ? 0.78 : 0.8));
    if (hoch) {
      final trenn = unten - (n > 4 ? 23.5 : 13);
      seite = Rect.fromLTRB(frei.left, oben, frei.right, trenn - 1.5);
      stapel = Rect.fromLTRB(frei.left, trenn, frei.right, unten);
    } else {
      final breit = math.min(frei.width, (unten - oben) * (eng ? 3.4 : 2.7)), links = frei.center.dx - breit / 2, trenn = links + breit * 0.63;
      seite = Rect.fromLTRB(links, oben, trenn - 1.5, unten);
      stapel = Rect.fromLTRB(trenn + 1, oben, links + breit, unten);
    }
    feld = _raster(seite.deflate(1.4), 1.1);
    lose = _raster(stapel, 1.3);
    // Zum Ansehen bleibt darunter Platz für eine Zeile, zum Spielen nicht.
    ansicht = _mitte(Rect.fromLTRB(seite.left, seite.top, seite.right, seite.bottom - (hoch ? 10 : 6.4)));
    spielt = _mitte(hoch ? Rect.fromLTRB(seite.left, oben, seite.right, unten - 8) : Rect.fromLTRB(seite.left, oben + 0.6, stapel.right, g.height * (eng ? 0.94 : 0.88)));
    final f = math.min(math.min(frei.width / seite.width, (unten - oben) / seite.height), 1.5);
    schluss = Rect.fromCenter(center: Offset(frei.center.dx, (oben + unten) / 2), width: seite.width * f, height: seite.height * f);
  }

  static const _v = Comicgriff.breit / Comicgriff.hoch;
  final Rect frei;
  final Size g;
  final int n;
  late final bool hoch;

  /// [ansicht]: ein loses Bild zum Ansehen, [spielt]: das Bild, in dem gerade etwas geschieht, [schluss]: die volle Seite am Ende.
  late final Rect seite, stapel, ansicht, spielt, schluss;

  /// Die leeren Felder der Seite und die losen Bilder.
  late final List<Rect> feld, lose;

  static Rect _mitte(Rect r) {
    final b = math.min(r.width, r.height * _v);
    return Rect.fromCenter(center: r.center, width: b, height: b / _v);
  }

  /// Verteilt [n] Bilder so auf Zeilen, dass sie möglichst groß werden.
  List<Rect> _raster(Rect r, double luft) {
    var zeilen = 1, breit = 0.0;
    for (var z = 1; z <= n; z++) {
      final s = (n / z).ceil(), b = math.min((r.width - luft * (s - 1)) / s, (r.height - luft * (z - 1)) / z * _v);
      if (b > breit) {
        breit = b;
        zeilen = z;
      }
    }
    final h = breit / _v, o = <Rect>[];
    var rest = n;
    for (var z = 0; z < zeilen; z++) {
      final s = (rest / (zeilen - z)).ceil(), y = r.center.dy + (z - (zeilen - 1) / 2) * (h + luft);
      rest -= s;
      for (var i = 0; i < s; i++) {
        o.add(Rect.fromCenter(center: Offset(r.center.dx + (i - (s - 1) / 2) * (breit + luft), y), width: breit, height: h));
      }
    }
    return o;
  }
}

/// Zeichnet mit dicker Tusche: eine Farbe, ein Rand, ein paar Punkte.
class Tusche extends Stift {
  Tusche(super.c, super.samen);

  static const schwarz = Color(0xFF1D1920);

  void form(Path p, Color f, [double b = 0.42]) {
    c.drawPath(p, Paint()..color = f);
    if (b > 0) linie(p, schwarz, b);
  }

  void eck(double l, double o, double r, double u, Color f, [double rund = 0, double b = 0.42]) => form(Path()..addRRect(RRect.fromLTRBR(l, o, r, u, Radius.circular(rund))), f, b);

  /// Rasterpunkte in [r], wie gedruckt.
  void punkte(Rect r, Color f, {double weit = 1.3, double gross = 0.5}) {
    final o = <Offset>[];
    var z = 0;
    for (var y = r.top; y <= r.bottom; y += weit * 0.87, z++) {
      for (var x = r.left + (z.isOdd ? weit / 2 : 0); x <= r.right; x += weit) {
        o.add(Offset(x, y));
      }
    }
    c.drawPoints(ui.PointMode.points, o, Paint()
      ..strokeWidth = gross
      ..strokeCap = StrokeCap.round
      ..color = f);
  }

  /// Eine Zeile Handschrift. [bis]: So weit ist sie zu sehen.
  void zeile(double x, double y, double breit, Color f, {double bis = 1, double b = 0.34, double hoch = 1.5}) {
    final p = Path();
    var u = x;
    while (u < x + breit) {
      final wort = z.zwischen(2, 5), ende = math.min(u + wort, x + breit);
      if (u > x + breit * bis) break;
      p.moveTo(u, y);
      while (u < ende) {
        final d = z.zwischen(0.55, 0.85), a = (z.naechste() < 0.22 ? -1.0 : -0.45) * hoch * z.zwischen(0.7, 1);
        p.quadraticBezierTo(u + d * 0.2, y + a, u + d * 0.6, y + a * 0.6);
        p.quadraticBezierTo(u + d * 0.8, y + 0.1, u + d, y);
        u += d;
      }
      u += 1.1;
    }
    linie(p, f, b);
  }

  void komma(Offset o, double k, [Color f = schwarz]) => c.drawPath(
    Path()
      ..moveTo(o.dx - 0.5 * k, o.dy - 0.3 * k)
      ..cubicTo(o.dx - 0.4 * k, o.dy - 1.1 * k, o.dx + 0.9 * k, o.dy - 0.9 * k, o.dx + 0.6 * k, o.dy + 0.2 * k)
      ..cubicTo(o.dx + 0.4 * k, o.dy + 1.1 * k, o.dx - 0.4 * k, o.dy + 1.6 * k, o.dx - 0.9 * k, o.dy + 1.8 * k)
      ..cubicTo(o.dx - 0.3 * k, o.dy + 1 * k, o.dx - 0.1 * k, o.dy + 0.6 * k, o.dx - 0.5 * k, o.dy - 0.3 * k),
    Paint()..color = f,
  );

  /// Eine Hand, die auf [spitze] zeigt und von unten rechts kommt.
  void zeigehand(Offset spitze, {required Color haut, required Color aermel, Color stulpe = const Color(0xFFF7F3EA), double k = 1, double w = -0.6}) {
    c
      ..save()
      ..translate(spitze.dx, spitze.dy)
      ..rotate(w)
      ..scale(k);
    form(vieleck(const [Offset(-1.6, 16), Offset(6.8, 16), Offset(10.5, 40), Offset(-4.5, 40)]), aermel);
    eck(-2.1, 13.6, 7.2, 16.8, stulpe, 0.6);
    eck(-2.2, 6.3, 6.4, 14.4, haut, 2.7);
    form(gedreht(Path()..addRRect(RRect.fromLTRBR(-1.2, -3.2, 1.2, 3.2, const Radius.circular(1.2))), 0.5, const Offset(-2.4, 10)), haut);
    eck(-1.2, -0.2, 1.3, 8.6, haut, 1.2);
    c.drawRect(const Rect.fromLTRB(-0.95, 6.8, 1.05, 9.4), Paint()..color = haut);
    for (final x in [1.5, 3.2, 4.8]) {
      strich(Offset(x, 6.8), Offset(x, 9.6), schwarz, 0.32);
    }
    c.restore();
  }

  /// Eine Faust um etwas herum, der Arm geht nach [w].
  void faust(Offset o, {required Color haut, required Color aermel, Color stulpe = const Color(0xFFF7F3EA), double k = 1, double w = 0}) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(w)
      ..scale(k);
    form(vieleck(const [Offset(5.6, -3.2), Offset(5.6, 3.2), Offset(34, 6), Offset(34, -6)]), aermel);
    eck(4.2, -3.5, 7, 3.5, stulpe, 0.6);
    eck(-3, -3.3, 5, 3.3, haut, 2.4);
    for (final y in [-1.6, 0.0, 1.6]) {
      strich(Offset(-2.7, y), Offset(0.6, y), schwarz, 0.3);
    }
    c.restore();
  }

  /// Hut und Haare von hinten: Von dieser Dame hat nie jemand das Gesicht gesehen.
  void glocke(Offset o, double k, Color hut, Color haar) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(k);
    form(Path()
      ..moveTo(-4.6, 0)
      ..cubicTo(-5.2, 5, -3, 6.4, 0, 6.4)
      ..cubicTo(3, 6.4, 5.2, 5, 4.6, 0)
      ..close(), haar);
    form(Path()
      ..moveTo(-6.4, 2)
      ..cubicTo(-5.6, -8.4, 5.6, -8.4, 6.4, 2)
      ..quadraticBezierTo(0, 4.4, -6.4, 2)
      ..close(), hut);
    linie(Path()
      ..moveTo(-5.7, -0.8)
      ..quadraticBezierTo(0, 1.6, 5.7, -0.8), ton(hut, -0.4), 1.1);
    strich(const Offset(4, -1.4), const Offset(6.4, -4), schwarz, 0.4);
    c.restore();
  }

  /// Drei Bögen neben etwas, das wackelt, klappert oder quietscht.
  void bogen(Offset o, double r, double w, [Color f = schwarz]) {
    for (var i = 0; i < 3; i++) {
      c.drawArc(Rect.fromCircle(center: o, radius: r + i * 1.3), w - 0.5, 1, false, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.4
        ..strokeCap = StrokeCap.round
        ..color = f);
    }
  }
}

/// Was ein Bild vom Spiel wissen muss.
class Comicstand {
  const Comicstand({required this.t, this.zeit = 0, this.ort, this.hand, this.haelt = 0, this.quietscht = 0, this.schau = 0, this.leute});

  /// Wie weit das Bild ist, und die Uhr.
  final double t, zeit;

  /// Was geführt wird, und wo der Zeiger ist, solange er drückt.
  final Offset? ort, hand;

  /// Wie fest gerade jemand hält, wie laut es eben gequietscht hat, wie lange man das Fertige schon ansieht (null bis eins).
  final double haelt, quietscht, schau;
  final FigureLook? Function(String id)? leute;
}

abstract final class Comicmaler {
  // ------------------------------------------------------------------- Tisch

  static void tisch(Canvas c, Comicplan p, String ort) {
    final s = Tusche(c, 41), g = p.g, schnee = ort == 'schnee';
    maleHolz(s, Path()..addRect((Offset.zero & g).inflate(1)), schnee ? const Color(0xFF8C7A68) : const Color(0xFF5B4636), h: 0);
    if (schnee) {
      // Ein Biertisch im Winter: Reste vom Schnee am Rand, zwei Schüsseln.
      for (var i = 0; i < 9; i++) {
        final links = i.isEven, o = Offset(links ? s.z.zwischen(-2, 3) : g.width - s.z.zwischen(-2, 3), g.height * (i + 0.5) / 9), f = s.klecks(o, s.z.zwischen(4, 8), s.z.zwischen(4, 9), unruhe: 0.24);
        s.schatten(f, h: 0.7, staerke: 0.35);
        c.drawPath(f, Paint()..color = const Color(0xFFF4F8FC));
      }
      for (final (o, f) in [(Offset(g.width * 0.06, g.height * 0.965), const Color(0xFFB7693A)), (Offset(g.width * 0.965, g.height * (p.hoch ? 0.135 : 0.2)), const Color(0xFF7D8C4C))]) {
        s
          ..koerper(kreisPfad(o, 6.4), const Color(0xFFEDE6DA), h: 1)
          ..koerper(kreisPfad(o, 5), f, h: 0)
          ..hauch(o - const Offset(1.4, 1.6), 2.4, const Color(0x66FFFFFF));
      }
    } else {
      // Nachts am Tisch vom Pförtner: grüne Schreibunterlage und der Kreis einer Lampe.
      s.koerper(Path()..addRRect(RRect.fromRectAndRadius(p.seite.expandToInclude(p.stapel).inflate(2.2), const Radius.circular(1.2))), const Color(0xFF3F5A4A), h: 0.6);
      c.drawRect(Offset.zero & g, Paint()..shader = ui.Gradient.radial(Offset(g.width * 0.45, g.height * 0.4), g.longestSide * 0.62, const [Color(0x55FFE3A0), Color(0x11FFE3A0), Color(0x88080608)], const [0, 0.5, 1]));
    }
  }

  /// Die leere Seite mit einem Feld für jedes Bild.
  static void seite(Canvas c, Comicplan p) {
    final s = Tusche(c, 43);
    s.papier(eckPfad(p.seite.center, p.seite.width, p.seite.height, 0.3), const Color(0xFFFBF7EA), h: 0.9);
    for (final (i, r) in p.feld.indexed) {
      c.drawRect(r, Paint()..color = const Color(0xFFF1EBD8));
      _gestrichelt(c, r, const Color(0xAA9C927C), 0.24);
      final t = TextPainter(text: TextSpan(text: '${i + 1}', style: TextStyle(fontFamily: MSchriftFamilie.papierHand, fontSize: r.height * 0.5, color: const Color(0x55786C56), fontWeight: FontWeight.w600)), textDirection: TextDirection.ltr)..layout();
      t.paint(c, r.center - Offset(t.width / 2, t.height / 2));
      t.dispose();
    }
  }

  static void _gestrichelt(Canvas c, Rect r, Color f, double b) {
    final p = Paint()
      ..strokeWidth = b
      ..color = f;
    for (var x = r.left; x < r.right; x += 1.6) {
      c
        ..drawLine(Offset(x, r.top), Offset(math.min(x + 0.9, r.right), r.top), p)
        ..drawLine(Offset(x, r.bottom), Offset(math.min(x + 0.9, r.right), r.bottom), p);
    }
    for (var y = r.top; y < r.bottom; y += 1.6) {
      c
        ..drawLine(Offset(r.left, y), Offset(r.left, math.min(y + 0.9, r.bottom)), p)
        ..drawLine(Offset(r.right, y), Offset(r.right, math.min(y + 0.9, r.bottom)), p);
    }
  }

  /// Das nächste leere Feld.
  static void naechstes(Canvas c, Rect r, double puls) => c.drawRect(
    r.inflate(0.2),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5
      ..color = Color.fromRGBO(214, 106, 48, 0.55 + 0.4 * puls),
  );

  // -------------------------------------------------------------------- Bild

  static const flaeche = Rect.fromLTWH(0, 0, Comicgriff.breit, Comicgriff.hoch);

  /// Nur Bleistift: So sieht ein Bild aus, in dem noch nichts geschehen ist. [t] bringt die Farbe zurück.
  static ColorFilter bleistift(double t) {
    final s = Curves.easeIn.transform(t.clamp(0.0, 1.0)), a = 0.299 * (1 - s), b = 0.587 * (1 - s), d = 0.114 * (1 - s), hell = 34 * (1 - s), k = 1 - 0.12 * (1 - s);
    return ColorFilter.matrix([(a + s) * k, b * k, d * k, 0, hell, a * k, (b + s) * k, d * k, 0, hell * 0.96, a * k, b * k, (d + s) * k, 0, hell * 0.84, 0, 0, 0, 1, 0]);
  }

  /// Das Bild [m] in seinen eigenen Einheiten, mit weißem Rand und schwarzem Rahmen.
  static void bild(Canvas c, Comicmotiv m, Comicstand s, {double? farbe}) {
    final voll = farbe ?? s.t;
    c
      ..drawRect(flaeche.inflate(1.1), Paint()..color = const Color(0xFFFFFDF6))
      ..save()
      ..clipRect(flaeche);
    if (voll < 0.999) c.saveLayer(flaeche, Paint()..colorFilter = bleistift(voll));
    zeichne(c, m, s);
    if (voll < 0.999) c.restore();
    c
      ..restore()
      ..drawRect(
        flaeche,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.7
          ..color = Tusche.schwarz,
      );
  }

  /// Der Kasten mit dem Satz dazu. Liefert, wie hoch er ist.
  static double kasten(Canvas c, String text, Offset oben, double breit, double grad, {double a = 1}) {
    final t = TextPainter(
      text: TextSpan(text: text, style: TextStyle(fontFamily: MSchriftFamilie.papierHand, fontSize: grad, height: 1.02, fontWeight: FontWeight.w600, color: Tusche.schwarz)),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    )..layout(maxWidth: breit - 3);
    // Kein einzelnes Wort in der letzten Zeile: so schmal, wie es ohne eine Zeile mehr geht.
    final hoch = t.height;
    for (var b = t.width - 1; b > 8; b--) {
      t.layout(maxWidth: b);
      if (t.height > hoch + 0.1) {
        t.layout(maxWidth: b + 1);
        break;
      }
    }
    final r = Rect.fromLTWH(oben.dx - t.width / 2 - 1.5, oben.dy, t.width + 3, t.height + 1.4);
    if (a > 0) {
      if (a < 1) c.saveLayer(r.inflate(1), Paint()..color = Color.fromRGBO(0, 0, 0, a));
      c
        ..drawRect(r, Paint()..color = const Color(0xFFFFE9A8))
        ..drawRect(
          r,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.32
            ..color = Tusche.schwarz,
        );
      t.paint(c, r.topLeft + const Offset(1.5, 0.7));
      if (a < 1) c.restore();
    }
    t.dispose();
    return r.height;
  }

  /// Eine Spur, der die Hand folgen soll. Der erste Punkt ist vorn.
  static void spur(Canvas c, List<Offset> o, double a) {
    for (final (i, p) in o.indexed) {
      final k = 1 - i / o.length;
      c.drawCircle(p, 0.35 + 0.95 * k, Paint()..color = Color.fromRGBO(224, 112, 46, (0.85 * k * a).clamp(0.0, 1.0)));
    }
  }

  /// Ein Ring, wo man anfassen soll.
  static void ring(Canvas c, Offset o, double zeit) {
    final u = zeit % 1.4 / 1.4;
    c
      ..drawCircle(o, 1.1, Paint()..color = const Color(0xE6E0702E))
      ..drawCircle(
        o,
        1.2 + 2.6 * u,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.5
          ..color = Color.fromRGBO(224, 112, 46, 1 - u),
      );
  }

  // ------------------------------------------------------------------ Motive

  static const _dame = Color(0xFF5B6470), _haar = Color(0xFFD9D6D0), _handschuh = Color(0xFFEFEBE4), _papier = Color(0xFFFDF8E8), _tinte = Color(0xFF2A3A6A);
  static final _figur = FigurePainter();

  static void zeichne(Canvas c, Comicmotiv m, Comicstand s) {
    final z = Tusche(c, 700 + m.index * 13);
    switch (m) {
      case Comicmotiv.schaukasten:
        _schaukasten(z, s);
      case Comicmotiv.brief:
        _brief(z, s);
      case Comicmotiv.einstecken:
        _einstecken(z, s);
      case Comicmotiv.schere:
        _schere(z, s);
      case Comicmotiv.einwurf:
        _einwurf(z, s);
      case Comicmotiv.wiegen:
        _wiegen(z, s);
      case Comicmotiv.komma:
        _komma(z, s);
      case Comicmotiv.taschentuch:
        _taschentuch(z, s);
      case Comicmotiv.zehen:
        _zehen(z, s);
      case Comicmotiv.kuchen:
        _kuchen(z, s);
      case Comicmotiv.tuer:
        _tuer(z, s);
      case Comicmotiv.liste:
        _liste(z, s);
      case Comicmotiv.seilbahn:
        _seilbahn(z, s);
    }
  }

  /// Dreißig Grad im Juli, und jemand liest mit Handschuhen.
  static void _schaukasten(Tusche z, Comicstand s) {
    z
      ..eck(-1, -1, 41, 31, const Color(0xFFBFE3EE), 0, 0)
      ..punkte(const Rect.fromLTRB(0, 0, 40, 12), const Color(0x44FFFFFF));
    z.form(kreisPfad(const Offset(37, 2), 5), const Color(0xFFFFD24A));
    for (var i = 0; i < 7; i++) {
      final w = math.pi * (0.5 + i * 0.13), d = 6.6 + 0.6 * math.sin(s.zeit * 3 + i);
      z.strich(const Offset(37, 2) + Offset.fromDirection(w, d), const Offset(37, 2) + Offset.fromDirection(w, d + 2.6), const Color(0xFFE59A1E), 0.6);
    }
    z.form(
      Path()
        ..moveTo(-1, 23)
        ..quadraticBezierTo(4, 20, 8, 23)
        ..quadraticBezierTo(14, 19.5, 20, 23)
        ..quadraticBezierTo(27, 20, 33, 23)
        ..quadraticBezierTo(37, 20.5, 41, 23)
        ..lineTo(41, 31)
        ..lineTo(-1, 31)
        ..close(),
      const Color(0xFF6BA84F),
    );
    for (final x in [9.0, 29.0]) {
      z.eck(x, 20, x + 2.2, 31, const Color(0xFF7A5230));
    }
    z
      ..form(vieleck(const [Offset(3.5, 4.4), Offset(20, 0.6), Offset(36.5, 4.4), Offset(35, 6), Offset(5, 6)]), const Color(0xFF9A4F35))
      ..eck(5.5, 5, 34.5, 23, const Color(0xFF9B6B3E), 0.6)
      ..eck(8, 6.8, 32, 21.4, _papier);
    for (final (i, (y, b)) in const [(10.2, 19.0), (14.7, 19.0), (19.2, 13.0)].indexed) {
      final u = (s.t * 3 - i).clamp(0.0, 1.0);
      if (u > 0) z.eck(10.4, y - 2.6, 10.4 + (b + 0.6) * u, y + 0.7, const Color(0x88FFD75E), 0.5, 0);
      z.zeile(10.6, y, b, _tinte);
    }
    // In der Scheibe spiegelt sich ein Hut. Mehr nicht.
    z.c
      ..save()
      ..clipRect(const Rect.fromLTRB(8, 6.8, 32, 21.4))
      ..saveLayer(null, Paint()..color = const Color(0x38000000));
    z
      ..form(ovalPfad(const Offset(27, 25), 17, 13), _dame)
      ..glocke(const Offset(27, 15), 0.95, _dame, _haar);
    z.c.restore();
    z
      ..form(vieleck(const [Offset(10, 21.4), Offset(18, 6.8), Offset(20.4, 6.8), Offset(12.4, 21.4)]), const Color(0x40FFFFFF), 0)
      ..form(vieleck(const [Offset(14, 21.4), Offset(22, 6.8), Offset(23, 6.8), Offset(15, 21.4)]), const Color(0x40FFFFFF), 0);
    z.c.restore();
    z.zeigehand((s.ort ?? const Offset(23, 18.5)) + const Offset(0, 1), haut: _handschuh, aermel: _dame, stulpe: ton(_dame, -0.3), k: 0.86);
  }

  /// Schwarze Tinte, sehr gerade.
  static void _brief(Tusche z, Comicstand s) {
    final auf = (s.t / 0.42).clamp(0.0, 1.0), raus = Curves.easeOut.transform(((s.t - 0.4) / 0.6).clamp(0.0, 1.0));
    z
      ..eck(-1, -1, 41, 31, const Color(0xFFC99A5E), 0, 0)
      ..punkte(const Rect.fromLTRB(0, 0, 40, 30), const Color(0x22704418));
    // Eine Sommerblume, eine Tasse, eine Ecke der Schreibmaschine.
    z
      ..eck(31.5, -3, 44, 6.5, const Color(0xFF4F6B63), 1.2)
      ..form(kreisPfad(const Offset(5, 5), 3.6), const Color(0xFFF4EFE4))
      ..form(kreisPfad(const Offset(5, 5), 2.6), const Color(0xFF7A4A24));
    for (final x in [33.5, 36.5, 39.5]) {
      z.form(kreisPfad(Offset(x, 4.2), 1), const Color(0xFFF7F3EA), 0.3);
    }
    if (auf > 0.5) {
      z.form(vieleck([const Offset(7, 13), Offset(20, 13 - 11 * (auf - 0.5) * 2), const Offset(33, 13)]), const Color(0xFFE6DCC4));
    }
    if (raus > 0) {
      final y = 14 - 12.5 * raus;
      z.eck(9.5, y, 30.5, y + 15, const Color(0xFFFFFEF8));
      for (var i = 0; i < 4; i++) {
        z.zeile(11.5, y + 3.4 + i * 2.7, i == 3 ? 8 : 17, Tusche.schwarz, hoch: 1.2, b: 0.3);
      }
    }
    z.eck(7, 13, 33, 28, const Color(0xFFF3EBD6));
    z.linie(
      Path()
        ..moveTo(7, 28)
        ..lineTo(17, 19.6)
        ..moveTo(33, 28)
        ..lineTo(23, 19.6),
      const Color(0x88807050),
      0.3,
    );
    if (auf <= 0.5) {
      z.form(vieleck([const Offset(7, 13), Offset(20, 13 + 8.5 * (1 - auf * 2)), const Offset(33, 13)]), const Color(0xFFFAF3E0));
    }
    z
      ..eck(28, 23, 31.6, 27, const Color(0xFF7FA6B8), 0, 0.3)
      ..zeile(11, 25.4, 13, Tusche.schwarz, hoch: 1.3);
  }

  /// Der Zettel, wie er wirklich war: Das Komma sitzt erst in der Mitte.
  static void _zettel(Tusche z, double y, {double x = 12.5, double b = 15}) {
    z.eck(x, y, x + b, y + 15.5, const Color(0xFFFFF6CF));
    z
      ..zeile(x + 1.6, y + 3.4, b - 3.4, _tinte)
      ..zeile(x + 1.6, y + 6.6, b * 0.5, _tinte)
      ..komma(Offset(x + b * 0.7, y + 6.3), 1.1, _tinte)
      ..zeile(x + 1.6, y + 10, b - 3, _tinte)
      ..zeile(x + 1.6, y + 13.2, b * 0.62, _tinte);
  }

  static void _einstecken(Tusche z, Comicstand s) {
    final o = s.ort ?? const Offset(20, 17);
    z
      ..eck(-1, -1, 41, 31, const Color(0xFFF0D9A8), 0, 0)
      ..punkte(const Rect.fromLTRB(0, 0, 40, 30), const Color(0x33D08A3A));
    // Ein Fenster im Vereinsheim, draußen ist August.
    z
      ..eck(2, 1.5, 10, 11.5, const Color(0xFFA8D8E8))
      ..form(kreisPfad(const Offset(5, 9.5), 2.6), const Color(0xFF6BA84F), 0.3)
      ..strich(const Offset(6, 1.5), const Offset(6, 11.5), Tusche.schwarz, 0.42)
      ..strich(const Offset(2, 6.5), const Offset(10, 6.5), Tusche.schwarz, 0.42);
    z
      ..eck(8, 15, 32, 29, const Color(0xFFDCCFAE))
      ..form(vieleck(const [Offset(8, 15), Offset(20, 7.5), Offset(32, 15)]), const Color(0xFFE9DEC2));
    z.c
      ..save()
      ..translate(o.dx - 20, 0);
    _zettel(z, o.dy - 7);
    z
      ..faust(Offset(27.8, o.dy - 3), haut: const Color(0xFFEBC3A2), aermel: const Color(0xFF4E8A84), k: 0.72, w: -0.7)
      ..c.restore();
    z
      ..form(vieleck(const [Offset(8, 15), Offset(20, 23.5), Offset(32, 15), Offset(32, 29), Offset(8, 29)]), const Color(0xFFF7EFDA))
      ..zeile(13, 27, 12, _tinte, hoch: 1.2);
  }

  /// Niemand weiß, wo das war. Darum gibt es hier auch keinen Raum.
  static void _schere(Tusche z, Comicstand s) {
    final x = 5 + 30 * s.t, ab = 1.3 * s.t + 14 * Curves.easeIn.transform(s.schau);
    z
      ..eck(-1, -1, 41, 31, const Color(0xFF6A5E7A), 0, 0)
      ..punkte(const Rect.fromLTRB(0, 0, 40, 30), const Color(0x554A4058), weit: 1.6, gross: 0.8);
    // Die Schnittlinie macht in der Mitte einen winzigen Hopser: Die Schere hat eine Scharte.
    double kante(double u) => 16.5 - 0.75 * math.exp(-math.pow((u - 20) / 0.7, 2));
    List<Offset> linie(double von, double bis) => [for (var u = von; u <= bis + 0.01; u += 0.5) Offset(u, kante(u))];
    z.c.save();
    z.c
      ..translate(8, 16.5 + ab)
      ..rotate(0.06 * s.t + 0.22 * s.schau)
      ..translate(-8, -16.5);
    z.form(Path()..addPolygon([...linie(7, 33), const Offset(33, 28), const Offset(7, 28)], true), const Color(0xFFFFF6CF));
    z
      ..zeile(10, 21, 20, _tinte)
      ..zeile(10, 25, 13, _tinte);
    z.c.restore();
    z.form(Path()..addPolygon([const Offset(7, 3), const Offset(33, 3), ...linie(7, 33).reversed], true), const Color(0xFFFFF6CF));
    z
      ..zeile(10, 8, 20, _tinte)
      ..zeile(10, 12.6, 13, _tinte)
      ..komma(const Offset(25.4, 12.2), 1.4, _tinte);
    if (s.t < 1) {
      for (var u = x + 1; u < 33; u += 2) {
        z.strich(Offset(u, 16.5), Offset(math.min(u + 1.1, 33), 16.5), const Color(0xAA8A6A4A), 0.24);
      }
    }
    // Lange, alte Klingen, und niemand, der sie hält.
    final auf = 0.05 + 0.2 * (0.5 + 0.5 * math.cos(s.t * 30)), hopst = -0.9 * math.exp(-math.pow((x - 20) / 1.4, 2));
    z.c
      ..save()
      ..translate(x - 9, 16.5 + hopst);
    for (final w in [auf, -auf]) {
      z.c
        ..save()
        ..rotate(w);
      z
        ..form(vieleck([const Offset(-1, -0.9), Offset(12.6, w > 0 ? -0.5 : 0.5), const Offset(-1, 0.9)]), const Color(0xFFD5DBE4))
        ..strich(const Offset(0, 0), const Offset(11, 0), const Color(0x88FFFFFF), 0.24)
        ..form(vieleck(const [Offset(-1, -0.8), Offset(-8, -0.9), Offset(-8, 0.9), Offset(-1, 0.8)]), const Color(0xFF3B3440));
      z.linie(ovalPfad(Offset(-11.4, w > 0 ? -0.8 : 0.8), 7, 5), const Color(0xFF3B3440), 1.5);
      z.c.restore();
    }
    z.form(kreisPfad(Offset.zero, 0.9), const Color(0xFFB99A4A), 0.3);
    z.c.restore();
  }

  /// Ein Gesicht von der Seite, aus schwarzem Papier. Er sieht nach links, und er zählt gerade etwas.
  static void _profil(Tusche z, Offset o, double k, Color f) => z.c.drawPath(
    gedreht(
      Path()
        ..moveTo(1.6 * k, 2.6 * k)
        ..cubicTo(1.4 * k, 1.4 * k, 2.2 * k, 0.6 * k, 1.9 * k, -1.1 * k)
        ..cubicTo(1.5 * k, -2.7 * k, -0.9 * k, -2.8 * k, -1.4 * k, -1.3 * k)
        ..lineTo(-1.4 * k, -0.7 * k)
        ..lineTo(-2.3 * k, 0.2 * k)
        ..lineTo(-1.5 * k, 0.4 * k)
        ..lineTo(-1.8 * k, 0.9 * k)
        ..lineTo(-1.4 * k, 1.1 * k)
        ..cubicTo(-1.5 * k, 1.9 * k, -0.9 * k, 1.9 * k, -0.4 * k, 1.8 * k)
        ..lineTo(-0.6 * k, 2.6 * k)
        ..close(),
      0,
      o,
    ),
    Paint()..color = f,
  );

  static void _einwurf(Tusche z, Comicstand s) {
    const lampe = Offset(9.5, 5.4);
    final o = s.ort ?? const Offset(29, 15), rein = s.t > 0.5 ? ((s.t - 0.5) * 2).clamp(0.0, 1.0) : 0.0, nah = (1 - (o - const Offset(9.5, 9)).distance / 6).clamp(0.0, 1.0);
    z
      ..eck(-1, -1, 41, 31, const Color(0xFF4C6A78), 0, 0)
      ..punkte(const Rect.fromLTRB(0, 0, 40, 30), const Color(0x33203038));
    z.c.drawCircle(lampe, 17, Paint()..shader = ui.Gradient.radial(lampe, 17, const [Color(0xCCFFEFB0), Color(0x00FFEFB0)]));
    // Bretterwand mit Briefkästen.
    for (var x = 20.0; x < 42; x += 4.4) {
      z.eck(x, 3, x + 4.4, 31, const Color(0xFF9A7650), 0, 0.3);
    }
    z
      ..eck(22.4, 9, 37.4, 25, const Color(0xFF4E8A5A), 1)
      ..form(
        Path()
          ..moveTo(21.6, 10.4)
          ..quadraticBezierTo(29.9, 3.6, 38.2, 10.4)
          ..close(),
        const Color(0xFF3B6E48),
      )
      ..eck(26, 19, 34, 22.4, const Color(0xFFF3E6C4), 0.3, 0.3)
      ..zeile(27, 21.4, 6, _tinte, hoch: 1.2)
      ..eck(24, 13.6, 35.8, 16.4, const Color(0xFF1C2A20), 0.8);
    z
      ..strich(Offset(lampe.dx, -1), Offset(lampe.dx, 2.6), Tusche.schwarz, 0.5)
      ..form(vieleck([lampe + const Offset(-4, 0), lampe + const Offset(-1.6, -3), lampe + const Offset(1.6, -3), lampe + const Offset(4, 0)]), const Color(0xFFE0A93A))
      ..form(ovalPfad(lampe + const Offset(0, 0.3), 4.4, 2), const Color(0xFFFFF6CC), 0.3);
    // Der schwarze Umschlag. Gegen das Licht sieht man, was darin ist.
    final flach = 1 - 0.86 * ((rein - 0.72) / 0.28).clamp(0.0, 1.0);
    if (rein < 0.99) {
      z.c
        ..save()
        ..translate(o.dx, o.dy)
        ..scale(1, flach);
      z.eck(-5.4, -3.8, 5.4, 3.8, Color.lerp(const Color(0xFF24202A), const Color(0xFFB98A3E), nah * 0.75)!, 0.3);
      z.linie(
        Path()
          ..moveTo(-5.2, -3.6)
          ..lineTo(0, 0.8)
          ..lineTo(5.2, -3.6),
        const Color(0x66000000),
        0.3,
      );
      if (nah > 0.05) _profil(z, const Offset(0.4, 0), 1.25, Color.fromRGBO(20, 14, 18, nah));
      z.c.restore();
      z.faust(o + const Offset(-4.4, 3.4), haut: const Color(0xFFEFCDB2), aermel: const Color(0xFFB08AC0), k: 0.6, w: 2.3);
    } else {
      z.bogen(const Offset(29.9, 15), 7.4, -math.pi / 2, const Color(0xAAFFFFFF));
    }
  }

  static void _wiegen(Tusche z, Comicstand s) {
    final auf = math.sin(s.zeit * 4.2) * 1.5 * s.haelt;
    z
      ..eck(-1, -1, 41, 31, const Color(0xFFF2C879), 0, 0)
      ..punkte(const Rect.fromLTRB(0, 0, 40, 30), const Color(0x44FFFFFF));
    // Das Gartentor, und daneben eine Sonnenblume, die zusieht.
    for (var x = 26.0; x < 41; x += 3.4) {
      z.form(vieleck([Offset(x, 31), Offset(x, 8), Offset(x + 1.2, 6), Offset(x + 2.4, 8), Offset(x + 2.4, 31)]), const Color(0xFFF7F3EA));
    }
    z
      ..eck(25, 12, 42, 14, const Color(0xFFF7F3EA))
      ..linie(
        Path()
          ..moveTo(5, 31)
          ..quadraticBezierTo(3, 18, 6, 8),
        const Color(0xFF4F8A3E),
        1,
      );
    for (var i = 0; i < 11; i++) {
      z.form(gedreht(ovalPfad(const Offset(0, -3.8), 2, 3.6), i * math.pi * 2 / 11, const Offset(6, 7)), const Color(0xFFFFC32E), 0.3);
    }
    z.form(kreisPfad(const Offset(6, 7), 2.5), const Color(0xFF6E4420));
    final y = 20.5 + auf;
    z
      ..form(vieleck([Offset(-2, y - 1), Offset(9, y - 1.6), Offset(9, y + 6), Offset(-2, y + 9)]), const Color(0xFF3A5C8C))
      ..eck(8, y - 2, 11.4, y + 6.4, const Color(0xFFE8C14A), 0.6)
      ..form(
        Path()
          ..moveTo(11, y + 0.4)
          ..cubicTo(13, y - 1, 26, y + 0.2, 31.6, y - 0.6)
          ..cubicTo(33.4, y - 0.4, 33.2, y + 2, 31.4, y + 2.2)
          ..cubicTo(26, y + 3.6, 22, y + 6.6, 11, y + 5)
          ..close(),
        const Color(0xFFE8BE9A),
      )
      ..strich(Offset(21, y + 2.2), Offset(30, y + 1), const Color(0x885A3420), 0.3);
    z.c
      ..save()
      ..translate(21, y - 4.6)
      ..rotate(0.05 * math.sin(s.zeit * 4.2 + 1) * s.haelt);
    z.eck(-8, -4.8, 8, 4.6, const Color(0xFF24202A), 0.4);
    z.linie(
      Path()
        ..moveTo(-7.8, -4.6)
        ..lineTo(0, 1)
        ..lineTo(7.8, -4.6),
      const Color(0x88857C92),
      0.34,
    );
    z.c.restore();
    z.form(
      Path()
        ..moveTo(12, y + 1.4)
        ..cubicTo(12.6, y - 4, 16.4, y - 3.6, 16.2, y - 0.6)
        ..quadraticBezierTo(15.6, y + 1.4, 14, y + 2),
      const Color(0xFFE8BE9A),
    );
    if (s.haelt > 0.4) {
      z
        ..bogen(Offset(21, y - 4), 10.5, -math.pi / 2 - 0.9)
        ..bogen(Offset(21, y - 4), 10.5, -math.pi / 2 + 0.9);
    }
    // Er wiegt so viel wie eine Feder. Die sinkt, solange gewogen wird.
    final f = Offset(31 + 2.4 * math.sin(s.t * 9), 2 + 14 * s.t);
    z.c
      ..save()
      ..translate(f.dx, f.dy)
      ..rotate(0.5 * math.cos(s.t * 9));
    z
      ..form(
        Path()
          ..moveTo(-4, 0.6)
          ..quadraticBezierTo(0, -2.8, 4.4, -0.8)
          ..quadraticBezierTo(0.4, 2, -4, 0.6),
        const Color(0xFFFFFFFF),
        0.34,
      )
      ..strich(const Offset(-5.4, 0.9), const Offset(3, -0.5), Tusche.schwarz, 0.26);
    z.c.restore();
  }

  static void _komma(Tusche z, Comicstand s) {
    z
      ..eck(-1, -1, 41, 31, const Color(0xFF9BBFA8), 0, 0)
      ..punkte(const Rect.fromLTRB(0, 0, 40, 30), const Color(0x33406A50));
    // Unten hört das Blatt auf. Der Schnitt hat einen Hopser.
    z.schatten(Path()..addRect(const Rect.fromLTRB(6, 2, 34, 23)), h: 0.8);
    z.form(
      Path()..addPolygon([const Offset(6, 2), const Offset(34, 2), for (var u = 34.0; u >= 6; u -= 0.5) Offset(u, 23 - 0.75 * math.exp(-math.pow((u - 20) / 0.7, 2)))], true),
      const Color(0xFFFFF6CF),
    );
    for (final (i, (y, b)) in const [(9.4, 20.0), (14.4, 20.0), (19.4, 12.5)].indexed) {
      final u = (s.t * 3 - i).clamp(0.0, 1.0);
      if (u > 0) z.eck(9.6, y - 2.6, 9.6 + (b + 0.8) * u, y + 0.7, const Color(0x99FFC85A), 0.5, 0);
      z.zeile(10, y, b, _tinte);
    }
    final gross = 1.4 + 2.2 * Curves.elasticOut.transform(s.schau.clamp(0.0, 1.0));
    z.komma(const Offset(25, 18.8), s.schau > 0 ? gross : 1.4, s.schau > 0 ? const Color(0xFFC2552E) : _tinte);
    if (s.schau > 0.15) {
      // Danach kommt nur noch Tisch.
      for (var i = 0; i < 3; i++) {
        z.kreis(Offset(14 + i * 6.0, 27), 0.5, Color.fromRGBO(29, 25, 32, (s.schau * 3 - i * 0.5).clamp(0.0, 1.0)));
      }
    }
    z.zeigehand((s.ort ?? const Offset(24.5, 19)) + Offset(1.5 * s.schau, 1.2 + 9 * s.schau), haut: const Color(0xFFF0CBB0), aermel: const Color(0xFFC46A4A), k: 0.86);
  }

  // ------------------------------------------------------------- Die Dame

  static void _taschentuch(Tusche z, Comicstand s) {
    z
      ..eck(-1, -1, 41, 31, const Color(0xFFE9B9A8), 0, 0)
      ..punkte(const Rect.fromLTRB(0, 0, 40, 30), const Color(0x44FFFFFF));
    // Der Spiegel in der Maske, mit seinen Lampen.
    z.eck(4, -3, 36, 17, const Color(0xFFBFD6DA), 1);
    for (var i = 0; i < 6; i++) {
      for (final x in [4.0, 36.0]) {
        z.form(kreisPfad(Offset(x, 1.2 + i * 3.1), 1), const Color(0xFFFFF0B4), 0.3);
      }
    }
    const mantel = _dame;
    final m = Path()
      ..moveTo(6, 32)
      ..cubicTo(6.4, 21, 9, 17.4, 15.6, 15.6)
      ..lineTo(24.4, 15.6)
      ..cubicTo(31, 17.4, 33.6, 21, 34, 32)
      ..close();
    z
      ..form(m, mantel)
      ..linie(
        Path()
          ..moveTo(20, 19)
          ..lineTo(20, 31)
          ..moveTo(11.4, 31)
          ..quadraticBezierTo(11.4, 25, 13, 22)
          ..moveTo(28.6, 31)
          ..quadraticBezierTo(28.6, 25, 27, 22),
        ton(mantel, -0.4),
        0.34,
      )
      ..form(
        Path()
          ..moveTo(13, 17.6)
          ..quadraticBezierTo(20, 12.4, 27, 17.6)
          ..quadraticBezierTo(20, 20.4, 13, 17.6),
        ton(mantel, 0.14),
      )
      ..glocke(const Offset(20, 9), 1.02, ton(mantel, -0.2), _haar);
    // Der Staub. Er kommt nicht von der Straße.
    const n = 58;
    z.c
      ..save()
      ..clipPath(m);
    for (var i = 0; i < n; i++) {
      final o = Offset(z.z.zwischen(8, 32), z.z.zwischen(17.5, 30)), r = z.z.zwischen(0.35, 1);
      if (i >= s.t * n) z.kreis(o, r, const Color(0xE6E9DEC8));
    }
    z.c.restore();
    final o = s.hand ?? Offset(33 - 3 * s.schau, 23 + 9 * s.schau);
    if (s.hand != null) {
      for (var i = 0; i < 4; i++) {
        final w = s.zeit * 7 + i * 1.6;
        z.kreis(o + Offset(math.cos(w) * 5.5, math.sin(w * 1.3) * 3 - 2), 0.8 + 0.3 * math.sin(w), const Color(0x99F4ECDC));
      }
    }
    final tuch = <Offset>[for (var i = 0; i < 12; i++) o + Offset(math.cos(i * math.pi / 6) * 4.6, math.sin(i * math.pi / 6) * 3.4) * (i.isEven ? 1.08 : 0.9)];
    z
      ..form(Stift.weich(tuch), const Color(0xFFFFFFFF))
      ..linie(gedreht(ovalPfad(Offset.zero, 6, 4), 0.2, o), const Color(0xFF9DB7D6), 0.3)
      ..faust(o + const Offset(1.4, 1.2), haut: const Color(0xFFE8BE9A), aermel: const Color(0xFF8A5AA0), k: 0.7, w: 0.75);
  }

  /// Von ihr sieht man hier nur die Schuhe: Kalbsleder, handgenäht. Vor jedem Mikrofon geht sie auf den Zehen.
  static void _zehen(Tusche z, Comicstand s) {
    final p = s.t * 6;
    z
      ..eck(-1, -1, 41, 31, const Color(0xFF3F5E86), 0, 0)
      ..punkte(const Rect.fromLTRB(0, 0, 40, 18), const Color(0x44A9C6E8));
    // Schloss Dover, gemalt. Hinten sieht man die Latten.
    for (var i = 0; i < 4; i++) {
      final x = -4 + i * 15.0 - s.t * 6;
      z.eck(x, 3, x + 11, 19, const Color(0xFF8E98A8));
      for (var k = 0; k < 3; k++) {
        z.eck(x + k * 4.2, 0.4, x + k * 4.2 + 2.6, 3.4, const Color(0xFF8E98A8));
      }
      z.eck(x + 4, 8, x + 7, 13.4, const Color(0xFFFFE08A), 1.4);
    }
    z.eck(-1, 18.6, 41, 31, const Color(0xFFC08A4E));
    for (var i = -3; i < 9; i++) {
      final x = i * 8.0 - (s.t * 24) % 8;
      z.strich(Offset(x + 6, 18.8), Offset(x, 31), const Color(0x885A3818), 0.3);
    }
    z.strich(const Offset(0, 24), const Offset(40, 24), const Color(0x665A3818), 0.3);
    // Die Füße der Mikrofone ziehen vorbei, eins nach dem anderen, und keins hört etwas.
    for (var i = 0; i < 4; i++) {
      final x = 34 + i * 15.0 - s.t * 44;
      if (x < -6 || x > 46) continue;
      z
        ..eck(x - 0.5, -1, x + 0.5, 21, const Color(0xFF2C2A32), 0, 0.3)
        ..form(ovalPfad(Offset(x, 21), 8, 2.6), const Color(0xFF2C2A32), 0.3)
        ..eck(x - 1.7, 3, x + 1.7, 8.4, const Color(0xFFC9CCD2), 1.6)
        ..strich(Offset(x - 1.6, 5), Offset(x + 1.6, 5), Tusche.schwarz, 0.24)
        ..strich(Offset(x - 1.6, 6.4), Offset(x + 1.6, 6.4), Tusche.schwarz, 0.24);
    }
    z.form(
      Path()
        ..moveTo(9, -1)
        ..lineTo(31, -1)
        ..lineTo(32.6, 7.6 + 0.4 * math.sin(p * math.pi))
        ..quadraticBezierTo(20, 10, 7.4, 7.6 - 0.4 * math.sin(p * math.pi))
        ..close(),
      _dame,
    );
    for (final hinten in [true, false]) {
      // Zwei Schritte sind einmal links und einmal rechts.
      final u = ((p + (hinten ? 1 : 0)) % 2) / 2, vor = u < 0.5 ? -5 + 20 * u : 5 - 20 * (u - 0.5), hebt = u < 0.5 ? math.sin(u * 2 * math.pi) * 3.2 : 0.0;
      final x = 19 + vor + (hinten ? 2 : -1), y = (hinten ? 25.0 : 27.6) - hebt, f = hinten ? const Color(0xFF7E3F26) : const Color(0xFFA0522E);
      z
        ..form(vieleck([Offset(x - 1.6, 7), Offset(x + 1.6, 7), Offset(x + 0.7, y - 7), Offset(x - 1.7, y - 6.6)]), hinten ? const Color(0xFFD9BFA6) : const Color(0xFFE8CDB2))
        ..form(
          Path()
            ..moveTo(x - 2.6, y - 8.4)
            ..cubicTo(x - 1.6, y - 5.6, x + 0.6, y - 5.8, x + 1.4, y - 7)
            ..cubicTo(x + 3, y - 3.4, x + 6, y - 2, x + 7.2, y - 0.9)
            ..quadraticBezierTo(x + 7.6, y, x + 6, y)
            ..lineTo(x + 3, y)
            ..cubicTo(x + 0.6, y - 1.6, x - 0.8, y - 4, x - 2.4, y - 5)
            ..close(),
          f,
        )
        ..strich(Offset(x - 2.3, y - 5), Offset(x - 3.4, y - 1.4), Tusche.schwarz, 0.9);
    }
    if (s.t > 0 && s.t < 1) z.linie(Path()..addArc(Rect.fromCircle(center: const Offset(36, 26), radius: 1.6), 0.4, 4.4), const Color(0x88FFFFFF), 0.4);
  }

  static void _maschine(Tusche z, Offset o, {required int taste, Color f = const Color(0xFF3F6E78)}) {
    z.c
      ..save()
      ..translate(o.dx, o.dy);
    z
      ..form(vieleck(const [Offset(-10, 0), Offset(10, 0), Offset(13, 13), Offset(-13, 13)]), f)
      ..eck(-10.4, -3.4, 10.4, 1, ton(f, -0.2), 1);
    for (var r = 0; r < 3; r++) {
      for (var i = 0; i < 8; i++) {
        final an = taste >= 0 && r * 8 + i == (taste * 7 + 3) % 24, m = Offset((i - 3.5) * (2.35 + r * 0.24), 3.4 + r * 3.1 + (an ? 0.7 : 0));
        z.form(kreisPfad(m, 1), an ? const Color(0xFFFFC85A) : const Color(0xFFF7F3EA), 0.3);
      }
    }
    z.c.restore();
  }

  static void _kuchen(Tusche z, Comicstand s) {
    final n = (s.t * 10).round();
    z
      ..eck(-1, -1, 41, 31, const Color(0xFFE6C48E), 0, 0)
      ..punkte(const Rect.fromLTRB(0, 0, 40, 30), const Color(0x33FFFFFF));
    // Die Tür steht offen. Draußen ist nur Flur.
    z
      ..eck(1, 1.6, 9.4, 24, const Color(0xFF5E6E86))
      ..form(vieleck(const [Offset(1, 18), Offset(9.4, 16.4), Offset(9.4, 24), Offset(1, 24)]), const Color(0xFF8A94A4), 0.3)
      ..form(vieleck(const [Offset(9.4, 1.6), Offset(12.6, 3.4), Offset(12.6, 26), Offset(9.4, 24)]), const Color(0xFF9A5C3A));
    z.eck(-1, 24.6, 41, 31, const Color(0xFF8A5A34));
    // Er redet, und sie tippt.
    z.form(
      Path()
        ..addRRect(RRect.fromLTRBR(23.6, 1, 39, 9.6, const Radius.circular(3)))
        ..addPolygon(const [Offset(35, 9.2), Offset(39.4, 12.6), Offset(37.4, 8.8)], true),
      const Color(0xFFFFFFFF),
    );
    z.c.drawRect(const Rect.fromLTRB(35.2, 8, 37.6, 9.3), Paint()..color = const Color(0xFFFFFFFF));
    for (var i = 0; i < 3; i++) {
      z.zeile(25.4, 3.8 + i * 2.2, i == 2 ? 7 : 11.6, Tusche.schwarz, hoch: 1.1, b: 0.3, bis: 0.4 + 0.6 * s.t);
    }
    z.eck(14.6, 3, 27.4, 15, const Color(0xFFFFFEF8));
    for (var i = 0; i < 5; i++) {
      final u = (s.t * 5 - i).clamp(0.0, 1.0);
      if (u > 0) z.strich(Offset(16.2, 5 + i * 1.7), Offset(16.2 + (i == 4 ? 6 : 9.6) * u, 5 + i * 1.7), Tusche.schwarz, 0.5);
    }
    _maschine(z, const Offset(21, 15.6), taste: s.t > 0 && s.t < 1 ? n : -1);
    // Eine gute Sekretärin isst mit der linken Hand.
    z
      ..form(ovalPfad(const Offset(35, 26.6), 9.6, 3.6), const Color(0xFFF7F3EA))
      ..form(ovalPfad(const Offset(35, 26.4), 6.4, 2), const Color(0xFFDDE6EA), 0.24);
    final rest = 1 - (n ~/ 3) / 3.6, b = 6 * rest;
    z
      ..form(vieleck([Offset(32, 21), Offset(32 + b, 21.8), Offset(32 + b, 26.4), const Offset(32, 26)]), const Color(0xFFE8B45A))
      ..form(vieleck([Offset(32, 23), Offset(32 + b, 23.8), Offset(32 + b, 24.6), const Offset(32, 23.8)]), const Color(0xFFB4503C), 0.2)
      ..form(vieleck([Offset(32, 20), Offset(32 + b, 20.9), Offset(32 + b, 22), const Offset(32, 21.2)]), const Color(0xFFFFF4E0));
    for (var i = 0; i < n ~/ 3 * 4; i++) {
      z.kreis(Offset(z.z.zwischen(31, 39), z.z.zwischen(26.4, 28)), 0.26, const Color(0xFFB07A34));
    }
  }

  static void _tuer(Tusche z, Comicstand s) {
    final o = s.ort ?? const Offset(25.5, 16), f = ((o.dx - 12) / 13.5).clamp(0.0, 1.0), rand = 11.6 + 16.6 * f, schraeg = 2.8 * (1 - f);
    z
      ..eck(-1, -1, 41, 31, const Color(0xFF6B7F8E), 0, 0)
      ..punkte(const Rect.fromLTRB(0, 0, 40, 26), const Color(0x33304050))
      ..eck(-1, 26, 41, 31, const Color(0xFF9C8462))
      ..eck(5, 0.4, 31.4, 27.6, const Color(0xFF7A4A30), 0.4);
    // Drinnen: Licht, ein Tisch, eine Torte und jemand, der viel zu erzählen hat.
    z.c
      ..save()
      ..clipRect(const Rect.fromLTRB(7, 2.4, 29.4, 27));
    z
      ..eck(6, 1, 31, 28, const Color(0xFFFFE3A0), 0, 0)
      ..punkte(const Rect.fromLTRB(6, 1, 31, 28), const Color(0x44FFFFFF))
      ..form(ovalPfad(const Offset(25, 25), 12, 14), const Color(0xFF6A4C3A))
      ..form(kreisPfad(const Offset(25, 14), 3.6), const Color(0xFFE3B796))
      ..linie(kreisPfad(const Offset(23.4, 13.8), 1.1), Tusche.schwarz, 0.3)
      ..linie(kreisPfad(const Offset(26.2, 13.8), 1.1), Tusche.schwarz, 0.3)
      ..form(ovalPfad(const Offset(25, 16.4), 1.6, 1 + 0.6 * math.sin(s.zeit * 9).abs()), const Color(0xFF5A2A20), 0.24)
      ..eck(13, 21.4, 31, 23.4, const Color(0xFF8A5A34))
      ..form(vieleck(const [Offset(16, 21.4), Offset(16.4, 18.6), Offset(20.4, 18.6), Offset(20.8, 21.4)]), const Color(0xFFFFF4E0));
    z.c.restore();
    // Der Lichtstreifen auf dem Boden wird mit der Tür schmaler.
    z.form(vieleck([Offset(rand, 27.6), const Offset(29.4, 27.6), const Offset(34, 31), Offset(rand + 2, 31)]), const Color(0x99FFE9B0), 0);
    z.form(vieleck([const Offset(7, 2.4), Offset(rand, 2.4 + schraeg), Offset(rand, 27.2 - schraeg * 0.6), const Offset(7, 27.2)]), const Color(0xFFB8764A));
    for (final (a, b) in [(5.0, 13.0), (15.6, 24.6)]) {
      z.linie(vieleck([Offset(8.6, a), Offset(rand - 1.4, a + schraeg * 0.6), Offset(rand - 1.4, b - schraeg * 0.3), Offset(8.6, b)]), const Color(0xFF6E3E22), 0.34);
    }
    for (final y in [6.0, 23.4]) {
      z.eck(6.2, y - 1.2, 7.8, y + 1.2, const Color(0xFFD9B04A), 0, 0.3);
    }
    z.form(kreisPfad(Offset(rand - 2.4, 16), 1), const Color(0xFFE8C14A));
    // Vier Finger in einem hellen Handschuh. Mehr war nie zu sehen.
    for (var i = 0; i < 4; i++) {
      z.eck(rand - 2.2, 10.6 + i * 1.8, rand + 1.2, 12.3 + i * 1.8, _handschuh, 0.8, 0.34);
    }
    if (s.quietscht > 0) {
      for (final y in [6.0, 23.4]) {
        z.bogen(Offset(7, y), 2 + 2 * s.quietscht, math.pi, Color.fromRGBO(190, 60, 30, s.quietscht));
      }
    }
    if (s.schau > 0.1) {
      // Jetzt ist es dunkel, und innen klappert es weiter.
      z.c.drawRect(flaeche, Paint()..color = Color.fromRGBO(20, 24, 44, 0.34 * s.schau));
      for (var i = 0; i < 3; i++) {
        z.kreis(Offset(18.0 + i * 2.4, 29.2), 0.5, Color.fromRGBO(255, 233, 176, (s.schau * 3 - i * 0.6).clamp(0.0, 1.0)));
      }
    }
  }

  static void _ziffer(Tusche z, String t, Offset o, double g, Color f) {
    final p = TextPainter(text: TextSpan(text: t, style: TextStyle(fontFamily: MSchriftFamilie.papierMaschine, fontSize: g, height: 1, color: f)), textDirection: TextDirection.ltr)..layout();
    p.paint(z.c, o - Offset(0, p.height * 0.8));
    p.dispose();
  }

  static void _liste(Tusche z, Comicstand s) {
    final o = s.ort ?? const Offset(9, 11.5), x = s.t >= 1 ? 0.0 : (o.dx - 31) * 0.5 + 5.5, n = (s.t * 6).floor();
    z
      ..eck(-1, -1, 41, 31, const Color(0xFFB9C4CC), 0, 0)
      ..punkte(const Rect.fromLTRB(0, 0, 40, 30), const Color(0x44FFFFFF))
      ..eck(-1, 24, 41, 31, const Color(0xFF7E5A3C));
    // Das Fenster der Halle, dahinter Schnee und das Seil.
    z.eck(30, 1.4, 39, 9.6, const Color(0xFF9FC0D8));
    for (var i = 0; i < 9; i++) {
      z.kreis(Offset(30.6 + z.z.zwischen(0, 8), 1.8 + (z.z.zwischen(0, 7.4) + s.zeit * 1.4) % 7.4), 0.34, const Color(0xFFFFFFFF));
    }
    // Links hängt, was abgeschrieben wird: sieben Punkte in einer eiligen Schrift.
    z.c
      ..save()
      ..translate(1.6, 1.6)
      ..rotate(-0.03);
    z.eck(0, 0, 11, 19.6, const Color(0xFFFFF6CF));
    for (var i = 0; i < 7; i++) {
      final y = 3 + i * 2.5, letzter = i == 6;
      if (letzter && s.schau > 0) z.eck(0.6, y - 1.9, 10.4, y + 0.7, Color.fromRGBO(255, 150, 80, 0.7 * s.schau), 0.4, 0);
      _ziffer(z, '${i + 1}', Offset(1, y), 2.1, _tinte);
      z.zeile(3, y, z.z.zwischen(5.4, 7), _tinte, hoch: 1.1, b: 0.28);
    }
    z.form(kreisPfad(const Offset(5.5, 0.8), 0.7), const Color(0xFFC2552E), 0.3);
    z.c.restore();
    // Auf der Walze stehen am Ende nur sechs.
    z.c
      ..save()
      ..translate(x, 0);
    z.eck(17.4, 0.6 - 1.2 * s.t, 31, 14, const Color(0xFFFFFEF8));
    for (var i = 0; i < n; i++) {
      final y = 2.6 + i * 1.8 - 1.2 * s.t;
      _ziffer(z, '${i + 1}', Offset(18.4, y + 0.4), 1.8, Tusche.schwarz);
      z.strich(Offset(20.6, y), Offset(20.6 + 5 + (i * 3.7) % 4, y), Tusche.schwarz, 0.42);
    }
    z
      ..eck(13.6, 11, 34, 14.6, const Color(0xFF2C2A32), 1.6)
      ..eck(11.4, 11.8, 14, 13.8, const Color(0xFFC9CCD2), 0.6)
      ..eck(33.6, 11.8, 36.2, 13.8, const Color(0xFFC9CCD2), 0.6);
    z.c.restore();
    _maschine(z, const Offset(24.4, 16.4), taste: -1);
    if (s.t < 1) z.zeigehand(o + const Offset(2.4, 1), haut: _handschuh, aermel: _dame, stulpe: ton(_dame, -0.3), k: 0.7, w: -0.5);
  }

  static void _seilbahn(Tusche z, Comicstand s) {
    final auf = s.t >= 0.999 ? 1.0 : s.haelt;
    z
      ..eck(-1, -1, 41, 31, const Color(0xFFA9C4DC), 0, 0)
      ..punkte(const Rect.fromLTRB(0, 0, 40, 20), const Color(0x55FFFFFF))
      ..form(vieleck(const [Offset(-1, 17), Offset(9, 5), Offset(17, 14), Offset(26, 3), Offset(41, 17), Offset(41, 24), Offset(-1, 24)]), const Color(0xFFE6EFF6))
      ..strich(const Offset(-1, 1.6), const Offset(41, 6.4), Tusche.schwarz, 0.4)
      ..form(
        Path()
          ..moveTo(-1, 25)
          ..quadraticBezierTo(20, 22.6, 41, 25)
          ..lineTo(41, 31)
          ..lineTo(-1, 31)
          ..close(),
        const Color(0xFFFFFFFF),
      );
    // Die Kabine und ihre Tür. Sie fällt zu, sobald sie niemand hält.
    z
      ..strich(const Offset(12, 3), const Offset(12, 6), Tusche.schwarz, 0.9)
      ..eck(2, 6, 22, 27, const Color(0xFFD9763A), 2.4)
      ..eck(4, 9, 9.4, 16, const Color(0xFFCFE6F0), 0.8)
      ..eck(11, 8.4, 20.4, 26.4, const Color(0xFF4A2E22), 0.6);
    final look = s.leute?.call('karl') ?? const FigureLook(coat: Color(0xFF2F4A6B), skin: Color(0xFFE0B999), hair: Color(0xFF6B5A48), hatColor: Color(0xFF2F4A6B), hat: 'none', build: 'broad');
    final kx = 36 - 20.5 * s.t, drin = s.t > 0.96;
    z.c.save();
    if (s.t > 0.75) z.c.clipRect(Rect.fromLTRB(11, 0, drin ? 20.4 : 41, 26.4));
    z.c
      ..translate(kx, 28 - 1.6 * s.t)
      ..scale(0.4);
    _figur.standing(z.c, Offset.zero, look, facing: 3 * math.pi / 4, walk: s.t * 34, moveAmt: s.haelt > 0.2 && s.t < 1 ? 1 : 0, ruhe: s.zeit);
    z.c.restore();
    // Die Tür: offen steht sie zum Betrachter hin.
    final breit = 9.4 * (1 - 0.86 * auf);
    z
      ..form(vieleck([const Offset(11, 8.4), Offset(11 + breit, 8.4 + 1.6 * auf), Offset(11 + breit, 26.4 + 1.8 * auf), const Offset(11, 26.4)]), const Color(0xFFE88C4A))
      ..form(vieleck([Offset(11 + breit * 0.18, 11), Offset(11 + breit * 0.82, 11 + auf), Offset(11 + breit * 0.82, 17 + auf), Offset(11 + breit * 0.18, 17)]), const Color(0xFFCFE6F0), 0.3);
    // Sie steht davor, mit dem Rücken zu uns, und hält auf.
    // In der anderen Hand hat sie ihre kleine Schreibmaschine.
    const d = 6.2;
    z
      ..strich(const Offset(d - 1.3, 25), const Offset(d - 1.3, 29), const Color(0xFFE8CDB2), 1.3)
      ..strich(const Offset(d + 1.3, 25), const Offset(d + 1.3, 29), const Color(0xFFE8CDB2), 1.3);
    for (final x in [d - 1.5, d + 1.5]) {
      z.form(ovalPfad(Offset(x, 29.4), 2.2, 1.5), const Color(0xFFA0522E), 0.34);
    }
    final hand = Offset(11 + breit - 0.6, 17.4 + auf);
    z
      ..form(vieleck([const Offset(d + 2.6, 13.6), const Offset(d + 3.6, 16), hand + const Offset(-0.6, 1.2), hand + const Offset(-0.4, -1)]), _dame)
      ..form(kreisPfad(hand, 1.1), _handschuh, 0.34)
      ..form(
        Path()
          ..moveTo(d - 3.8, 13.6)
          ..quadraticBezierTo(d, 10.6, d + 3.8, 13.6)
          ..lineTo(d + 5.2, 26.4)
          ..quadraticBezierTo(d, 28, d - 5.2, 26.4)
          ..close(),
        _dame,
      )
      ..strich(const Offset(d, 15), const Offset(d, 26.6), ton(_dame, -0.4), 0.3)
      ..form(vieleck(const [Offset(d - 3.6, 13.8), Offset(d - 5.8, 21.6), Offset(d - 4, 22), Offset(d - 2.2, 15)]), _dame)
      ..form(kreisPfad(const Offset(d - 4.9, 22.4), 1), _handschuh, 0.34)
      ..eck(d - 6.4, 23.6, d - 1.2, 27.4, const Color(0xFF8A3E32), 0.7)
      ..glocke(const Offset(d, 9.6), 0.62, ton(_dame, -0.2), _haar);
    for (var i = 0; i < 16; i++) {
      z.kreis(Offset((z.z.zwischen(0, 40) + math.sin(s.zeit + i) * 1.4) % 40, (z.z.zwischen(0, 30) + s.zeit * (2 + i % 3)) % 30), 0.34 + (i % 3) * 0.12, const Color(0xE6FFFFFF));
    }
  }
}
