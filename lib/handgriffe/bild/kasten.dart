import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../stil/stil.dart' show MSchriftFamilie;
import '../sicherungen_spiel.dart';
import 'stift.dart';

/// Wo Anzeige, Sicherung und Schalter sitzen.
class Kastenplan {
  Kastenplan(Rect frei, Size g, this.zahl) {
    hoch = frei.height > frei.width;
    if (hoch) {
      m = math.min(frei.width / 50, frei.height / 86);
      kasten = Rect.fromLTWH(frei.center.dx - 24 * m, frei.top, 48 * m, 80 * m);
      anzeige = kasten.topLeft + Offset(14.5, 14.5) * m;
      sicherung = kasten.topLeft + Offset(37, 14) * m;
      _ecke = kasten.topLeft + Offset(1.5, 28) * m;
      _feld = Size(15 * m, 25.5 * m);
    } else {
      m = math.min(frei.width / 104, (g.height - frei.top) / 66);
      kasten = Rect.fromLTWH(frei.center.dx - 45 * m, frei.top + 1 * m, 90 * m, 57 * m);
      anzeige = kasten.topLeft + Offset(15, 15.5) * m;
      sicherung = kasten.topLeft + Offset(15, 41) * m;
      _ecke = kasten.topLeft + Offset(31, 2.5) * m;
      _feld = Size(19 * m, 26 * m);
    }
  }

  final int zahl;
  late final bool hoch;
  late final double m;
  late final Rect kasten;
  late final Offset anzeige, sicherung, _ecke;
  late final Size _feld;

  double get skala => 11 * m;
  double get sockel => 8.4 * m;

  /// Drei nebeneinander.
  Offset _oben(int i) => _ecke + Offset((i % 3 + 0.5) * _feld.width, (i ~/ 3) * _feld.height);
  Rect schild(int i) => Rect.fromCenter(center: _oben(i) + Offset(0, 9 * m), width: 12.6 * m, height: 9 * m);
  Offset name(int i) => _oben(i) + Offset(0, 1.5 * m);
  Offset schalter(int i) => _oben(i) + Offset(0, 19.2 * m);
  double get breit => _feld.width - 1 * m;

  int? bei(Offset p) {
    for (var i = 0; i < zahl; i++) {
      if (Rect.fromLTRB(_oben(i).dx - _feld.width / 2, _oben(i).dy, _oben(i).dx + _feld.width / 2, _oben(i).dy + _feld.height).contains(p)) return i;
    }
    return null;
  }
}

/// Ein Sicherungskasten, wie er unter jeder Kellertreppe hängt.
abstract final class Kastenbild {
  static const _tinte = Color(0xFF4A3A28), _bernstein = Color(0xFFFFC76A);

  static void wand(Canvas c, Size g, Kastenplan p, SicherungenSpiel spiel) {
    final s = Stift(c, 151), z = MaterialZufall(151), m = p.m;
    c.drawRect(Offset.zero & g, Paint()..color = const Color(0xFF4D4234));
    // Bruchsteine im Keller.
    for (var y = -4.0 * m, r = 0; y < g.height + 8 * m; y += 9.4 * m, r++) {
      for (var x = -10.0 * m - (r.isEven ? 0 : 7 * m); x < g.width + 10 * m;) {
        final b = z.zwischen(11, 19) * m;
        s.koerper(eckPfad(Offset(x + b / 2, y + 4.4 * m), b - 0.8 * m, 8.6 * m, 2 * m), misch(const Color(0xFF7D6E58), const Color(0xFF61543F), z.naechste()), h: 0.3 * m, glanz: 0.1, tief: 0.3, kante: 0.2 * m);
        x += b;
      }
    }
    // Kabel, die irgendwohin führen.
    for (final (i, f) in const [Color(0xFF2E2C2A), Color(0xFF8D8678), Color(0xFF2E2C2A), Color(0xFF6B5B45)].indexed) {
      final x = p.kasten.left + p.kasten.width * (0.2 + 0.2 * i);
      s
        ..strang(Path()..moveTo(x, p.kasten.top + 2 * m)..cubicTo(x + z.zwischen(-3, 3) * m, p.kasten.top - 10 * m, x + z.zwischen(-9, 9) * m, p.kasten.top - 14 * m, x + z.zwischen(-14, 14) * m, -4 * m), f, 1.5 * m, h: 0.8 * m)
        ..strang(Path()..moveTo(x, p.kasten.bottom - 2 * m)..cubicTo(x + z.zwischen(-3, 3) * m, p.kasten.bottom + 8 * m, x + z.zwischen(-9, 9) * m, p.kasten.bottom + 12 * m, x + z.zwischen(-20, 20) * m, g.height + 8 * m), f, 1.5 * m, h: 0.8 * m);
    }
    final k = Path()..addRRect(RRect.fromRectAndRadius(p.kasten, Radius.circular(2 * m)));
    s
      ..schatten(k, h: 2.2 * m, staerke: 0.7)
      ..koerper(k, const Color(0xFFDDD4BE), h: 1 * m, glanz: 0.2, tief: 0.26, kante: 0.34 * m)
      ..linie(Path()..addRRect(RRect.fromRectAndRadius(p.kasten.deflate(0.9 * m), Radius.circular(1.4 * m))), const Color(0x33403018), 0.2 * m);
    // Abgeplatzter Lack.
    for (var i = 0; i < 16; i++) {
      final a = i.isEven, o = Offset(a ? (z.naechste() < 0.5 ? p.kasten.left + 0.6 * m : p.kasten.right - 0.6 * m) : z.zwischen(p.kasten.left, p.kasten.right), a ? z.zwischen(p.kasten.top, p.kasten.bottom) : (z.naechste() < 0.5 ? p.kasten.top + 0.6 * m : p.kasten.bottom - 0.6 * m));
      s.koerper(s.klecks(o, z.zwischen(0.4, 1.1) * m, z.zwischen(0.3, 0.8) * m), const Color(0xFF7A6B57), h: 0, glanz: 0, tief: 0.2, kante: 0.08 * m);
    }
    _anzeige(c, s, p, spiel.grenze);
    // Der Sockel der Sicherung.
    s
      ..koerper(eckPfad(p.sicherung, 20 * m, 20 * m, 3 * m), const Color(0xFFEDE8DC), h: 0.6 * m, glanz: 0.3, tief: 0.2, kante: 0.2 * m)
      ..koerper(kreisPfad(p.sicherung, 8 * m), const Color(0xFF3A342C), h: 0, glanz: 0, tief: 0.3, kante: 0.2 * m);
    for (final x in const [-1.0, 1.0]) {
      final o = p.sicherung + Offset(x * 8, x * 8) * m;
      s
        ..metall(kreisPfad(o, 0.9 * m), const Color(0xFFB9BDBB), h: 0.1 * m)
        ..strich(o - Offset(0.5, 0.2) * m, o + Offset(0.5, 0.2) * m, const Color(0xFF4A4E4C), 0.2 * m);
    }
    for (var i = 0; i < p.zahl; i++) {
      _name(c, s, p, i, spiel.verbraucher[i].name);
      final r = p.schild(i);
      s
        ..metall(Path()..addRRect(RRect.fromRectAndRadius(r.inflate(0.7 * m), Radius.circular(1.2 * m))), const Color(0xFFB08A48), h: 0.3 * m)
        ..koerper(kreisPfad(p.schalter(i), 5.2 * m), const Color(0xFF2D2622), h: 0.7 * m, glanz: 0.24, tief: 0.3, kante: 0.2 * m)
        ..linie(kreisPfad(p.schalter(i), 4.3 * m), const Color(0x30FFFFFF), 0.18 * m);
    }
  }

  static void _name(Canvas c, Stift s, Kastenplan p, int i, String text) {
    final m = p.m, o = p.name(i);
    var gross = 3.3 * m;
    TextPainter satz() => TextPainter(
      text: TextSpan(text: text, style: TextStyle(fontFamily: MSchriftFamilie.papierHand, fontSize: gross, height: 1, fontWeight: FontWeight.w700, color: _tinte)),
      textDirection: ui.TextDirection.ltr,
      maxLines: 1,
    )..layout();
    var t = satz();
    while (t.width > p.breit - 1.6 * m && gross > 1.8 * m) {
      t.dispose();
      gross *= 0.94;
      t = satz();
    }
    s.koerper(gedreht(eckPfad(Offset.zero, t.width + 2.4 * m, 3.9 * m, 0.2 * m), (i.isEven ? 1 : -1) * 0.012, o), const Color(0xFFF7F0DC), h: 0.2 * m, kante: 0.06 * m);
    t
      ..paint(c, o - Offset(t.width / 2, t.height / 2))
      ..dispose();
  }

  static void _anzeige(Canvas c, Stift s, Kastenplan p, double grenze) {
    final m = p.m, o = p.anzeige, r = p.skala;
    s
      ..metall(kreisPfad(o, r + 1.6 * m), const Color(0xFFB08A48), h: 0.6 * m)
      ..koerper(kreisPfad(o, r), const Color(0xFFF6EFDC), h: 0, glanz: 0.06, tief: 0.14, kante: 0.2 * m);
    final bogen = Rect.fromCircle(center: o, radius: r * 0.8), von = _winkel(0, grenze), rot = _winkel(grenze, grenze), bis = _winkel(grenze * 1.4, grenze);
    c
      ..drawArc(bogen, von, rot - von, false, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.9 * m..color = const Color(0xFF7FA35C))
      ..drawArc(bogen, rot, bis - rot, false, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.7 * m..color = const Color(0xFFE07B2A));
    for (var i = 0; i <= (grenze * 1.4).floor(); i++) {
      final d = Offset.fromDirection(_winkel(i.toDouble(), grenze)), gross = i.isEven;
      s.strich(o + d * r * 0.86, o + d * r * (gross ? 0.7 : 0.76), _tinte, (gross ? 0.34 : 0.2) * m);
      if (!gross) continue;
      final t = TextPainter(
        text: TextSpan(text: '$i', style: TextStyle(fontFamily: MSchriftFamilie.ui, fontSize: (i == grenze ? 3.5 : 2.6) * m, height: 1, fontWeight: FontWeight.w700, color: i >= grenze ? const Color(0xFFB85A14) : _tinte)),
        textDirection: ui.TextDirection.ltr,
      )..layout();
      t
        ..paint(c, o + d * r * 0.54 - Offset(t.width / 2, t.height / 2))
        ..dispose();
    }
  }

  static double _winkel(double wert, double grenze) => math.pi * 0.78 + (wert / (grenze * 1.4)).clamp(0.0, 1.03) * math.pi * 1.44;

  static void nadel(Canvas c, Kastenplan p, SicherungenSpiel spiel, double t) {
    final m = p.m, o = p.anzeige, s = Stift(c, 152), r = p.skala;
    final zittert = spiel.strom > 0 ? 0.012 * math.sin(t * 31) * (spiel.strom >= spiel.grenze ? 2.4 : 1) : 0.0, d = Offset.fromDirection(_winkel(spiel.nadel, spiel.grenze) + zittert), q = Offset(-d.dy, d.dx);
    s
      ..strich(o + Offset(0.5, 0.7) * m, o + d * r * 0.78 + Offset(0.5, 0.7) * m, const Color(0x44000000), 0.6 * m)
      ..koerper(vieleck([o - d * 2.6 * m + q * 0.7 * m, o + d * r * 0.8, o - d * 2.6 * m - q * 0.7 * m]), const Color(0xFF2B2622), h: 0, glanz: 0.2, kante: 0)
      ..metall(kreisPfad(o, 1.3 * m), const Color(0xFFB08A48), h: 0.2 * m);
    c.drawPath(
      Path()..addArc(Rect.fromCircle(center: o, radius: r * 0.9), -2.5, 1.0)..arcTo(Rect.fromCircle(center: o + Offset(1.4, 2.2) * m, radius: r * 0.86), -1.5, -1.0, false)..close(),
      Paint()..color = const Color(0x30FFFFFF),
    );
  }

  /// Die Sicherung: ein Porzellanhut mit einem Fensterchen. Durchgebrannt ist es schwarz.
  static void sicherung(Canvas c, Kastenplan p, SicherungenSpiel spiel, double t) {
    final m = p.m, s = Stift(c, 153), g = spiel.gedreht, alt = g < 0.5, weit = spiel.heil ? 0.0 : math.sin(g * math.pi), r = p.sockel * (1 + 0.16 * weit);
    final o = p.sicherung + Offset(0, -2.4 * m * weit);
    if (weit > 0) s.kreis(p.sicherung + Offset(1, 1.6 + 1.6 * weit) * m, r * 0.96, const Color(0x55000000));
    // Ein gerändelter Rand, damit man sieht, dass sie sich dreht.
    final rand = Path();
    for (var i = 0; i <= 48; i++) {
      final a = i / 48 * 2 * math.pi, q = Offset.fromDirection(a, r * (i.isEven ? 1 : 0.95));
      i == 0 ? rand.moveTo(q.dx, q.dy) : rand.lineTo(q.dx, q.dy);
    }
    rand.close();
    s
      ..koerper(gedreht(rand, (alt ? -1 : 1) * g * 3 * math.pi, o), const Color(0xFFF4F0E6), h: 0.8 * m, glanz: 0.4, tief: 0.24, kante: 0.16 * m)
      ..koerper(kreisPfad(o, r * 0.72), const Color(0xFFFBF8F0), h: 0.2 * m, glanz: 0.3, tief: 0.1, kante: 0.1 * m);
    final mark = Offset.fromDirection((alt ? -1 : 1) * g * 3 * math.pi - math.pi / 2);
    s.strich(o + mark * r * 0.76, o + mark * r * 0.9, const Color(0xFF8A7A60), 0.6 * m);
    final kaputt = !spiel.heil && alt, heiss = spiel.hitze;
    s
      ..metall(kreisPfad(o, r * 0.44), const Color(0xFFB08A48), h: 0.1 * m)
      ..koerper(kreisPfad(o, r * 0.36), kaputt ? const Color(0xFF1C1816) : misch(const Color(0xFFE9E2CC), const Color(0xFFFF9A3C), heiss), h: 0, glanz: 0.1, tief: 0.2, kante: 0.08 * m);
    if (kaputt) {
      for (var i = 0; i < 9; i++) {
        final a = i * 0.72;
        s.hauch(o + Offset.fromDirection(a, r * (0.42 + 0.1 * (i % 3))), (1.8 + 0.8 * (i % 2)) * m, const Color(0x991C1816));
      }
    } else {
      s
        ..kreis(o, r * 0.12, const Color(0xFF4F87A0))
        ..strich(o + Offset(-r * 0.3, 0), o + Offset(r * 0.3, 0), misch(const Color(0xFF8D8678), const Color(0xFFFFF1C8), heiss), 0.24 * m);
    }
    if (heiss > 0.02) c.drawCircle(o, r * 1.5, Paint()..blendMode = BlendMode.plus..shader = RadialGradient(colors: [Color.fromRGBO(255, 150, 60, 0.6 * heiss), const Color(0x00FF963C)]).createShader(Rect.fromCircle(center: o, radius: r * 1.5)));
    // Wohin man dreht.
    if (!spiel.heil) {
      final a = Rect.fromCircle(center: p.sicherung, radius: p.sockel * 1.42), puls = 0.6 + 0.4 * math.sin(t * 5), w = alt ? -2.0 : 2.0;
      c.drawArc(a, -math.pi / 2 - w / 2, w, false, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.9 * m..strokeCap = StrokeCap.round..color = Color.fromRGBO(255, 199, 106, puls));
      final ende = -math.pi / 2 + w / 2, e = p.sicherung + Offset.fromDirection(ende, p.sockel * 1.42), v = Offset.fromDirection(ende + (alt ? -1 : 1) * math.pi / 2), n = Offset(-v.dy, v.dx);
      c.drawPath(vieleck([e + v * 2 * m, e + n * 1.5 * m, e - n * 1.5 * m]), Paint()..color = Color.fromRGBO(255, 199, 106, puls));
    }
  }

  /// Ein Schalter zum Drehen: quer ist aus, längs ist an.
  static void schalter(Canvas c, Kastenplan p, int i, double stellung, {bool blick = false}) {
    final m = p.m, s = Stift(c, 154), o = p.schalter(i), w = (1 - stellung) * math.pi / 2;
    if (blick) c.drawCircle(o, 6.2 * m, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.5 * m..color = const Color(0xDDFFFFFF));
    s
      ..koerper(gedreht(eckPfad(Offset.zero, 2.9 * m, 8.4 * m, 1.4 * m), w, o), const Color(0xFF55463A), h: 0.9 * m, glanz: 0.4, tief: 0.3, kante: 0.12 * m)
      ..koerper(gedreht(eckPfad(Offset.zero, 0.7 * m, 5.4 * m, 0.3 * m), w, o), const Color(0xFFE8DFC8), h: 0, kante: 0);
  }

  /// Das Schild über dem Schalter: Ist Strom da, leuchtet es, und das Ding darauf tut, was es tut.
  static void schild(Canvas c, Kastenplan p, int i, String was, double an, double t) {
    final m = p.m, r = p.schild(i), s = Stift(c, 155), o = r.center;
    final f = misch(const Color(0xFF4A4338), const Color(0xFFFFE3A6), an), linie = misch(const Color(0xFF9A8C74), const Color(0xFF5A3A18), an);
    c
      ..drawRRect(RRect.fromRectAndRadius(r, Radius.circular(0.8 * m)), Paint()..shader = RadialGradient(colors: [ton(f, 0.16), ton(f, -0.14)]).createShader(r))
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(r, Radius.circular(0.8 * m)))
      ..translate(o.dx, o.dy)
      ..scale(m);
    void strich(List<Offset> l, [double b = 0.5]) => c.drawPoints(ui.PointMode.polygon, l, Paint()..strokeWidth = b..strokeCap = StrokeCap.round..color = linie);
    switch (was) {
      case 'kette':
        final leine = Path()..moveTo(-6.4, -2.4)..quadraticBezierTo(-3.2, 2, 0, -1.6)..quadraticBezierTo(3.2, 2, 6.4, -2.4);
        s.linie(leine, linie, 0.4);
        final l = leine.computeMetrics().first;
        for (var j = 1; j < 8; j++) {
          final q = l.getTangentForOffset(l.length * j / 8)!.position + const Offset(0, 0.9), hell = an * (0.75 + 0.25 * math.sin(t * 3 + j * 2));
          if (hell > 0.05) s.hauch(q, 2, Color.fromRGBO(255, 236, 170, 0.8 * hell));
          s.kreis(q, 0.75, misch(linie, const [Color(0xFFE8A23C), Color(0xFF5E9CB8), Color(0xFF86B05E)][j % 3], hell));
        }
      case 'kessel':
        s
          ..koerper(Path()..moveTo(-3, -1)..lineTo(-2.4, 3.4)..lineTo(2.4, 3.4)..lineTo(3, -1)..close(), linie, h: 0, kante: 0)
          ..koerper(ovalPfad(const Offset(0, -1), 6.4, 1.8), ton(linie, 0.2), h: 0, kante: 0);
        strich(const [Offset(3.2, 0), Offset(4.4, 0.6), Offset(4, 2.2), Offset(2.8, 2)]);
        for (var j = 0; j < 3 && an > 0.05; j++) {
          final k = (t * 0.7 + j / 3) % 1;
          s.kreis(Offset((j - 1) * 1.5 + math.sin(t * 3 + j) * 0.4, -1.4 - 3 * k), 0.4 + 0.7 * k, Color.fromRGBO(255, 255, 255, 0.8 * an * (1 - k)));
        }
      case 'kuehlschrank':
        final w = an * math.sin(t * 40) * 0.08;
        s.koerper(eckPfad(Offset(w, 0), 4.8, 8, 0.8), linie, h: 0, kante: 0);
        c
          ..drawLine(Offset(-2.4 + w, -1.4), Offset(2.4 + w, -1.4), Paint()..strokeWidth = 0.3..color = f)
          ..drawLine(Offset(1.4 + w, -2.8), Offset(1.4 + w, -2), Paint()..strokeWidth = 0.4..color = f)
          ..drawLine(Offset(1.4 + w, -0.6), Offset(1.4 + w, 0.8), Paint()..strokeWidth = 0.4..color = f);
        for (final (x, y) in const [(-4.4, -2.0), (-5.2, 1.4), (4.6, -1.0), (5.2, 2.0)]) {
          for (var j = 0; j < 3; j++) {
            final d = Offset.fromDirection(j * math.pi / 3 + t * 0.4 * an, 0.8);
            c.drawLine(Offset(x, y) - d, Offset(x, y) + d, Paint()..strokeWidth = 0.26..color = linie.withValues(alpha: 0.3 + 0.6 * an));
          }
        }
      case 'treppe':
        strich(const [Offset(-6, 3.4), Offset(-3.4, 3.4), Offset(-3.4, 1.6), Offset(-0.8, 1.6), Offset(-0.8, -0.2), Offset(1.8, -0.2), Offset(1.8, -2), Offset(6, -2)], 0.7);
        for (final q in const [Offset(-4.4, -1.4), Offset(-0.4, -3)]) {
          if (an > 0.05) s.hauch(q, 3.6, Color.fromRGBO(255, 240, 180, 0.9 * an));
          s.kreis(q, 0.9, misch(linie, const Color(0xFFFFF6D8), an));
        }
      case 'strahler':
        s.koerper(eckPfad(const Offset(0, 0), 10.4, 5.6, 1), linie, h: 0, kante: 0);
        for (var j = -1; j <= 1; j++) {
          final y = j * 1.6, hell = an * (0.85 + 0.15 * math.sin(t * 9 + j));
          if (hell > 0.05) c.drawLine(Offset(-4.2, y), Offset(4.2, y), Paint()..strokeWidth = 1.6..strokeCap = StrokeCap.round..color = Color.fromRGBO(255, 150, 50, 0.4 * hell));
          c.drawLine(Offset(-4.2, y), Offset(4.2, y), Paint()..strokeWidth = 0.6..strokeCap = StrokeCap.round..color = misch(f, const Color(0xFFFF9A34), hell));
        }
      default:
        s.koerper(eckPfad(const Offset(-1.6, 0), 6, 7, 0.7), linie, h: 0, kante: 0);
        c
          ..drawCircle(const Offset(-1.6, 1), 1.9 + 0.16 * an * math.sin(t * 22), Paint()..color = f)
          ..drawCircle(const Offset(-1.6, 1), 0.8, Paint()..color = linie)
          ..drawCircle(const Offset(-3, -2.2), 0.4, Paint()..color = f)
          ..drawCircle(const Offset(-1.6, -2.2), 0.4, Paint()..color = f);
        for (var j = 0; j < 3; j++) {
          final hell = an * (0.5 + 0.5 * math.sin(t * 7 - j * 1.4));
          c.drawArc(Rect.fromCircle(center: const Offset(0.8, 0), radius: 2 + j * 1.4), -0.7, 1.4, false, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.45..strokeCap = StrokeCap.round..color = linie.withValues(alpha: 0.2 + 0.8 * hell));
        }
    }
    c.restore();
    if (an > 0.02) c.drawRRect(RRect.fromRectAndRadius(r.inflate(3 * m), Radius.circular(3 * m)), Paint()..blendMode = BlendMode.plus..shader = RadialGradient(colors: [_bernstein.withValues(alpha: 0.26 * an), const Color(0x00FFC76A)], stops: const [0.3, 1]).createShader(r.inflate(3 * m)));
  }

  /// Wie dunkel es unter der Treppe ist. Jemand hält eine Taschenlampe.
  static void licht(Canvas c, Size g, Kastenplan p, double hell, double t) {
    final alles = Offset.zero & g, o = p.kasten.center + Offset(math.sin(t * 0.7) * 2, math.cos(t * 0.9) * 1.6) * p.m, r = p.kasten.longestSide * 0.78;
    c.drawRect(alles, Paint()..shader = RadialGradient(colors: [Color.fromRGBO(18, 14, 24, 0.12 * (1 - hell)), Color.fromRGBO(18, 14, 24, 0.3 * (1 - hell)), Color.fromRGBO(12, 10, 18, 0.86 - 0.62 * hell)], stops: const [0, 0.55, 1]).createShader(Rect.fromCircle(center: o, radius: r)));
  }

  /// Nach dem Knall ist kurz alles weiß.
  static void blitz(Canvas c, Size g, double seitKnall) {
    if (seitKnall < 0.5) c.drawRect(Offset.zero & g, Paint()..color = Color.fromRGBO(255, 244, 214, 0.75 * math.pow(1 - seitKnall / 0.5, 3).toDouble()));
  }

  static void funken(Canvas c, Kastenplan p, double seitKnall) {
    if (seitKnall > 0.8) return;
    final z = MaterialZufall(9), k = seitKnall / 0.8;
    for (var i = 0; i < 26; i++) {
      final w = z.zwischen(0, 2 * math.pi), v = z.zwischen(8, 24) * p.m, o = p.sicherung + Offset.fromDirection(w, v * Curves.easeOutCubic.transform(k)) + Offset(0, 14 * p.m * k * k);
      c.drawCircle(o, 0.5 * p.m * (1 - k), Paint()..color = i.isEven ? const Color(0xFFFFE3A0) : const Color(0xFFFFA94A));
    }
  }
}
