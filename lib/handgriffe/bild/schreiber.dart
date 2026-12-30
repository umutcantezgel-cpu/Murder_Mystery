import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../stil/stil.dart' show MSchriftFamilie;
import '../kurve_spiel.dart';
import 'geraet.dart' show maleHolz;
import 'stift.dart';

/// Wo Kästchen, Papier, Rad und Zettel sitzen.
class Schreiberplan {
  Schreiberplan(Rect frei, Size g) {
    if (frei.height > frei.width) {
      m = math.min(frei.width / 50, frei.height / 88);
      final x = frei.center.dx;
      zettel = Rect.fromLTWH(x - 24 * m, frei.top - 0.5 * m, 48 * m, 15.5 * m);
      kasten = Rect.fromLTRB(x - 24 * m, zettel.bottom + 2 * m, x + 24 * m, math.min(frei.bottom - 1 * m, zettel.bottom + 86 * m));
    } else {
      m = math.min(frei.width / 116, (g.height - frei.top) / 60);
      final x = frei.center.dx - 54 * m;
      zettel = Rect.fromLTWH(x, frei.top + 3 * m, 46 * m, 25 * m);
      kasten = Rect.fromLTRB(x + 52 * m, frei.top - 3 * m, x + 104 * m, g.height - 3 * m);
    }
    papier = Rect.fromLTRB(kasten.left + 4 * m, kasten.top + 7 * m, kasten.right - 7 * m, kasten.bottom - 4 * m);
    rad = Rect.fromLTWH(kasten.right - 5.4 * m, papier.center.dy - 10 * m, 6.6 * m, 20 * m);
  }

  late final double m;
  late final Rect zettel, kasten, papier, rad;

  /// So hoch ist eine Stunde.
  double get stunde => 12.5 * m;

  /// Hier zeichnet die Nadel.
  double get nadel => papier.top + 7 * m;
  double y(double h, KurvenSpiel s) => nadel + (s.bis - h - s.rolle) * stunde;
  double h(double y, KurvenSpiel s) => s.bis - s.rolle - (y - nadel) / stunde;
  double x(double wert) => papier.left + 9.5 * m + wert * (papier.width - 13 * m);
}

/// Ein Temperaturschreiber: ein Kästchen, eine Rolle Papier und eine Nadel, die niemanden verrät, solange niemand fragt.
abstract final class Schreiberbild {
  static const _tinte = Color(0xFF3B3F9A), _raster = Color(0xFFD08A55), blei = Color(0xFF4A433C);
  static const fahnen = [Color(0xFFD9A441), Color(0xFF5E8FA8), Color(0xFF7FA35C), Color(0xFFD9763A), Color(0xFF9A7BB0)];

  /// Alles, was stillsteht: die Wand im Treppenhaus, der Heizkörper und das Kästchen.
  static void wand(Canvas c, Size g, Schreiberplan p) {
    final s = Stift(c, 131), z = MaterialZufall(131), m = p.m, sockel = g.height * 0.62;
    c.drawRect(Offset.zero & g, Paint()..shader = const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF8D846F), Color(0xFF5E5747)]).createShader(Offset.zero & g));
    c.drawRect(Rect.fromLTRB(0, sockel, g.width, g.height), Paint()..shader = const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF5E7466), Color(0xFF36463D)]).createShader(Rect.fromLTRB(0, sockel, g.width, g.height)));
    s
      ..strich(Offset(0, sockel), Offset(g.width, sockel), const Color(0xFF3B4A41), 0.8 * m)
      ..strich(Offset(0, sockel - 0.6 * m), Offset(g.width, sockel - 0.6 * m), const Color(0x44FFFFFF), 0.2 * m);
    for (var i = 0; i < 70; i++) {
      final o = Offset(z.zwischen(0, g.width), z.zwischen(0, g.height));
      s.strich(o, o + Offset(z.zwischen(-3, 3), z.zwischen(1, 5)) * m, i.isEven ? const Color(0x0EFFFFFF) : const Color(0x12000000), z.zwischen(0.1, 0.5) * m);
    }
    // Der Heizkörper darunter.
    for (var x = g.width / 2 - 60 * m; x < g.width / 2 + 60 * m; x += 6.4 * m) {
      s.koerper(eckPfad(Offset(x, g.height + 2 * m), 5.4 * m, 24 * m, 2.4 * m), const Color(0xFFD6CFBE), h: 0.8 * m, glanz: 0.24, tief: 0.34, kante: 0.14 * m);
    }
    // Das Kästchen aus grauem Blech mit einem Rahmen aus Messing.
    final k = Path()..addRRect(RRect.fromRectAndRadius(p.kasten, Radius.circular(2.4 * m)));
    s
      ..schatten(k, h: 2 * m, staerke: 0.6)
      ..koerper(k, const Color(0xFF77807C), h: 1.2 * m, glanz: 0.22, tief: 0.3, kante: 0.3 * m)
      ..linie(Path()..addRRect(RRect.fromRectAndRadius(p.kasten.deflate(1.2 * m), Radius.circular(1.6 * m))), const Color(0x33FFFFFF), 0.24 * m);
    for (final o in [p.kasten.topLeft + Offset(2.4, 2.4) * m, p.kasten.topRight + Offset(-2.4, 2.4) * m, p.kasten.bottomLeft + Offset(2.2, -2.2) * m, p.kasten.bottomRight + Offset(-2.2, -2.2) * m]) {
      s
        ..metall(kreisPfad(o, 0.9 * m), const Color(0xFFB9BDBB), h: 0.2 * m)
        ..strich(o - Offset(0.5, 0.3) * m, o + Offset(0.5, 0.3) * m, const Color(0xFF4A4E4C), 0.2 * m);
    }
    final r = p.papier.inflate(1.3 * m);
    s
      ..metall(Path()..addRRect(RRect.fromRectAndRadius(r, Radius.circular(1.1 * m))), const Color(0xFFC79C4B), h: 0.3 * m)
      ..koerper(Path()..addRect(p.papier.inflate(0.2 * m)), const Color(0xFF2B2823), h: 0, glanz: 0, tief: 0, kante: 0);
    // Oben am Rahmen: links Schnee, rechts Sonne.
    final kalt = Offset(p.x(0.04), p.papier.top - 4 * m), warm = Offset(p.x(0.96), p.papier.top - 4 * m);
    c.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTRB(kalt.dx + 3 * m, kalt.dy - 0.5 * m, warm.dx - 3 * m, kalt.dy + 0.5 * m), Radius.circular(0.5 * m)),
      Paint()..shader = const LinearGradient(colors: [Color(0xFF8FC1DA), Color(0xFFE9DFC2), Color(0xFFE8A24A)]).createShader(Rect.fromLTRB(kalt.dx, 0, warm.dx, 1)),
    );
    for (var i = 0; i < 6; i++) {
      final d = Offset.fromDirection(i * math.pi / 3 + math.pi / 6, 1.7 * m), q = Offset.fromDirection(i * math.pi / 3 + math.pi / 6 + 0.7, 0.7 * m), q2 = Offset.fromDirection(i * math.pi / 3 + math.pi / 6 - 0.7, 0.7 * m);
      s
        ..strich(kalt, kalt + d, const Color(0xFFDDF1FA), 0.3 * m)
        ..strich(kalt + d * 0.55, kalt + d * 0.55 + q, const Color(0xFFDDF1FA), 0.22 * m)
        ..strich(kalt + d * 0.55, kalt + d * 0.55 + q2, const Color(0xFFDDF1FA), 0.22 * m);
    }
    for (var i = 0; i < 8; i++) {
      final d = Offset.fromDirection(i * math.pi / 4);
      s.strich(warm + d * 1.3 * m, warm + d * 1.95 * m, const Color(0xFFF3B24F), 0.32 * m);
    }
    s.koerper(kreisPfad(warm, 0.95 * m), const Color(0xFFF3B24F), h: 0.1 * m, kante: 0.08 * m);
  }

  /// Der Streifen eines Lärmmessers, auf ein Brett mit zwei Walzen gespannt: ein Gartentisch bei Nacht, unter der Lampe.
  static void tisch(Canvas c, Size g, Schreiberplan p) {
    final s = Stift(c, 134), z = MaterialZufall(134), m = p.m, alles = Offset.zero & g;
    maleHolz(s, Path()..addRect(alles.inflate(1)), const Color(0xFF4B4136), h: 0);
    for (var y = 5.0 * m; y < g.height; y += 13 * m) {
      s
        ..strich(Offset(0, y), Offset(g.width, y), const Color(0xB3100C08), 0.7 * m)
        ..strich(Offset(0, y + 0.55 * m), Offset(g.width, y + 0.55 * m), const Color(0x26FFE7C2), 0.2 * m);
    }
    c.drawRect(
      alles,
      Paint()..shader = ui.Gradient.radial(Offset(p.papier.center.dx, p.papier.top + p.papier.height * 0.3), g.longestSide * 0.62, const [Color(0x59FFD48A), Color(0x1FFFC070), Color(0x00000000), Color(0xB3060A12)], const [0, 0.32, 0.55, 1]),
    );
    // Es regnet noch: Auf dem Holz stehen Tropfen.
    for (var i = 0; i < 90; i++) {
      final o = Offset(z.zwischen(0, g.width), z.zwischen(0, g.height)), r = z.zwischen(0.25, 0.95) * m;
      if (p.kasten.inflate(1.4 * m).contains(o)) continue;
      s
        ..kreis(o + Offset(0.15, 0.25) * m, r, const Color(0x59000000))
        ..kreis(o, r, const Color(0x338FA6B4))
        ..kreis(o - Offset(r * 0.35, r * 0.4), r * 0.26, const Color(0xCCFFF2D4));
    }
    // Das Brett, oben und unten eine Walze aus Messing.
    final k = Path()..addRRect(RRect.fromRectAndRadius(p.kasten, Radius.circular(1.6 * m)));
    s.schatten(k, h: 2 * m, staerke: 0.6);
    maleHolz(s, k, const Color(0xFF9A6B3F), h: 1.2 * m);
    s.linie(Path()..addRRect(RRect.fromRectAndRadius(p.kasten.deflate(1 * m), Radius.circular(1.1 * m))), const Color(0x40FFE7C2), 0.22 * m);
    s.koerper(Path()..addRect(p.papier.inflate(0.3 * m)), const Color(0xFF2B2823), h: 0, glanz: 0, tief: 0, kante: 0);
    for (final y in [p.papier.top - 0.9 * m, p.papier.bottom + 0.9 * m]) {
      s.metall(eckPfad(Offset(p.papier.center.dx, y), p.papier.width + 4 * m, 2 * m, 1 * m), const Color(0xFFC79C4B), h: 0.4 * m);
    }
    // Oben am Brett: in der Mitte ein Punkt für Stille, nach außen wird es laut.
    final mitte = Offset(p.x(0.5), p.papier.top - 4.4 * m);
    s.kreis(mitte, 0.55 * m, const Color(0xFF3A2414));
    for (final v in const [1.0, -1.0]) {
      for (var i = 1; i <= 5; i++) {
        final r = (0.6 + i * 0.28) * m;
        c.drawArc(Rect.fromCircle(center: mitte + Offset(v * (i * 3.1 - r / m) * m, 0), radius: r), v > 0 ? -0.9 : math.pi - 0.9, 1.8, false, Paint()..style = PaintingStyle.stroke..strokeCap = StrokeCap.round..strokeWidth = (0.2 + i * 0.07) * m..color = const Color(0xFF3A2414).withValues(alpha: 0.35 + i * 0.11));
      }
    }
  }

  /// Das Papier mit Stunden, Linie und Fähnchen.
  static void papier(Canvas c, Schreiberplan p, KurvenSpiel spiel, double t) {
    final m = p.m, r = p.papier, s = Stift(c, 132);
    c
      ..save()
      ..clipRect(r)
      ..drawRect(r, Paint()..color = const Color(0xFFF4ECD8));
    final oben = p.h(r.top, spiel), unten = p.h(r.bottom, spiel), links = p.x(0), rechts = p.x(1);
    final duenn = Paint()..color = _raster.withValues(alpha: 0.26)..strokeWidth = 0.14 * m, dick = Paint()..color = _raster.withValues(alpha: 0.7)..strokeWidth = 0.24 * m;
    for (var i = 0; i <= 20; i++) {
      final x = links + (rechts - links) * i / 20;
      c.drawLine(Offset(x, r.top), Offset(x, r.bottom), i % 5 == 0 ? dick : duenn);
    }
    if (spiel.laerm) {
      // Alle fünf Minuten steht die Uhrzeit da.
      for (var q = (unten / spiel.minute).ceil(); q <= (oben / spiel.minute).floor(); q++) {
        final y = p.y(q * spiel.minute, spiel), um = spiel.uhr * 60 + q;
        c.drawLine(Offset(links - (q % 5 == 0 ? 1 * m : 0), y), Offset(rechts, y), q % 5 == 0 ? dick : duenn);
        if (q % 5 == 0) _ziffer(c, '${um ~/ 60 % 24}.${'${um % 60}'.padLeft(2, '0')}', Offset(r.left + 5.5 * m, y), 2.7 * m);
      }
    }
    for (var q = (unten * 6).ceil(); q <= (oben * 6).floor() && !spiel.laerm; q++) {
      final y = p.y(q / 6, spiel);
      c.drawLine(Offset(links - (q % 6 == 0 ? 1.4 * m : 0), y), Offset(rechts, y), q % 6 == 0 ? dick : duenn);
      if (q % 6 == 0) _ziffer(c, '${(q ~/ 6) % 24}', Offset(r.left + 5.2 * m, y), 3.6 * m);
    }
    // Die Löcher, an denen das Rad das Papier packt.
    final loch = Paint()..color = const Color(0xFF3A342B);
    for (var q = (unten * 4).ceil(); q <= (oben * 4).floor(); q++) {
      final y = p.y(q / 4 + 0.125, spiel);
      c
        ..drawCircle(Offset(r.left + 1.4 * m, y), 0.55 * m, loch)
        ..drawCircle(Offset(r.right - 1.4 * m, y), 0.55 * m, loch);
    }
    final g = spiel.gezeigt;
    if (g != null) {
      final a = Rect.fromLTRB(links, p.y(g.um + g.lang + 0.15, spiel), rechts, p.y(g.um - 0.15, spiel));
      c.drawRRect(RRect.fromRectAndRadius(a, Radius.circular(1.4 * m)), Paint()..color = Color.fromRGBO(255, 196, 92, 0.24 + 0.16 * math.sin(t * 5)));
    }
    final linie = Path();
    final teil = spiel.laerm ? 1 / 300 : 1 / 110;
    var erster = true;
    for (var h = math.max(spiel.von, unten - 0.1); h <= math.min(spiel.bis, oben + 0.1); h += teil) {
      final o = Offset(p.x(spiel.wert(h)), p.y(h, spiel));
      erster ? linie.moveTo(o.dx, o.dy) : linie.lineTo(o.dx, o.dy);
      erster = false;
    }
    c.drawPath(linie, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.5 * m..strokeJoin = StrokeJoin.round..strokeCap = StrokeCap.round..color = _tinte);
    for (var i = 0; i < spiel.nummer; i++) {
      _fahne(c, s, p, spiel, i);
    }
    // Oben und unten biegt es sich um die Walzen.
    c.drawRect(r, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xB3201A12), Color(0x33201A12), Color(0x00201A12), Color(0x00201A12), Color(0x40201A12), Color(0xB3201A12)], stops: [0, 0.035, 0.09, 0.88, 0.95, 1]).createShader(r));
    c.restore();
  }

  static void _ziffer(Canvas c, String t, Offset o, double gross) {
    final p = _ziffern[(t, gross)] ??= TextPainter(
      text: TextSpan(text: t, style: TextStyle(fontFamily: MSchriftFamilie.ui, fontSize: gross, fontWeight: FontWeight.w700, color: _raster)),
      textDirection: ui.TextDirection.ltr,
    )..layout();
    p.paint(c, o - Offset(p.width / 2, p.height / 2));
  }

  static final _ziffern = <(String, double), TextPainter>{};

  /// Ein Fähnchen an der Stelle, mit Bleistift beschriftet.
  static void _fahne(Canvas c, Stift s, Schreiberplan p, KurvenSpiel spiel, int i) {
    final q = spiel.gesucht[i], m = p.m, o = Offset(p.x(spiel.wert(q.mitte)), p.y(q.mitte, spiel));
    if (o.dy < p.papier.top - 12 * m || o.dy > p.papier.bottom + 12 * m) return;
    final frisch = i == spiel.nummer - 1 && spiel.geschafft ? spiel.vorbei : 1.0, f = fahnen[i % fahnen.length], w = 0.3 * math.exp(-frisch * 5) * math.sin(frisch * 24);
    final t = _ziffern[(q.name, m)] ??= TextPainter(
      text: TextSpan(text: q.name, style: TextStyle(fontFamily: MSchriftFamilie.papierHand, fontSize: 3.5 * m, height: 1, fontWeight: FontWeight.w700, color: const Color(0xFF2E2923))),
      textDirection: ui.TextDirection.ltr,
    )..layout();
    // Die Fahne weht dorthin, wo Platz ist.
    final breit = t.width + 4 * m, nachLinks = o.dx + breit > p.papier.right - 2.4 * m, x = nachLinks ? -1.0 : 1.0;
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(w);
    s
      ..strich(Offset(0.5 * m, 0.6 * m), Offset(0.5 * m, -7.4 * m), const Color(0x40000000), 0.5 * m)
      ..koerper(vieleck([Offset(0, -8 * m), Offset(x * breit, -8 * m), Offset(x * (breit - 1.4 * m), -5.6 * m), Offset(x * breit, -3.2 * m), Offset(0, -3.2 * m)]), f, h: 0.4 * m, glanz: 0.16, kante: 0.1 * m)
      ..strich(Offset.zero, Offset(0, -8.4 * m), const Color(0xFFDADCDD), 0.4 * m)
      ..koerper(kreisPfad(Offset(0, -8.8 * m), 0.9 * m), f, h: 0.2 * m, glanz: 0.5, kante: 0.08 * m);
    t.paint(c, Offset(nachLinks ? -breit + 2.4 * m : 1.4 * m, -5.6 * m - t.height / 2));
    c.restore();
  }

  /// Die Nadel, das Glas davor und das Rad an der Seite.
  static void nadel(Canvas c, Schreiberplan p, KurvenSpiel spiel, double t) {
    final m = p.m, s = Stift(c, 133), r = p.papier, hoch = math.min(1.0, spiel.rolle * 3), zittert = hoch > 0 ? 0.0 : 0.004 * math.sin(t * 9);
    final spitze = Offset(p.x(spiel.wert(spiel.bis) + zittert), p.nadel - 1.6 * m * hoch), fuss = Offset(r.center.dx + 3 * m, r.top - 1.6 * m), d = spitze - fuss, w = d.direction;
    if (!spiel.laerm) {
      c
        ..save()
        ..clipRect(r.inflate(1 * m));
      s
        ..strich(fuss + Offset(0.8, 1) * m * (1 + hoch), spitze + Offset(0.8, 1) * m * (1 + hoch), const Color(0x55000000), 0.7 * m)
        ..metall(gedreht(vieleck([Offset(0, -0.7 * m), Offset(d.distance - 1 * m, -0.24 * m), Offset(d.distance, 0), Offset(d.distance - 1 * m, 0.24 * m), Offset(0, 0.7 * m)]), w, fuss), const Color(0xFFB9BDBB), h: 0.2 * m)
        ..kreis(spitze, 0.42 * m, _tinte);
      c.restore();
      s.metall(kreisPfad(fuss, 1.5 * m), const Color(0xFFC79C4B), h: 0.2 * m);
    }
    // Ein Streif Licht auf dem Glas.
    c
      ..save()
      ..clipRect(r)
      ..drawPath(vieleck([Offset(r.right - 16 * m, r.top), Offset(r.right - 9 * m, r.top), Offset(r.left + 6 * m, r.bottom), Offset(r.left - 1 * m, r.bottom)]), Paint()..color = const Color(0x12FFFFFF))
      ..restore();
    // Das Rad.
    final a = p.rad;
    s.koerper(Path()..addRRect(RRect.fromRectAndRadius(a, Radius.circular(1.6 * m))), const Color(0xFF2F2C29), h: 0.8 * m, glanz: 0.1, tief: 0.1, kante: 0.14 * m);
    c
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(a.deflate(0.3 * m), Radius.circular(1.4 * m)));
    const n = 22;
    for (var i = 0; i < n; i++) {
      final b = (i / n * 2 * math.pi - spiel.rolle * 1.25) % (2 * math.pi) - math.pi;
      if (b.abs() > math.pi / 2) continue;
      final y = a.center.dy + math.sin(b) * a.height / 2, dick = 0.95 * m * math.cos(b);
      c
        ..drawRect(Rect.fromLTRB(a.left, y - dick, a.right, y), Paint()..color = Color.fromRGBO(214, 190, 142, 0.25 + 0.5 * math.cos(b)))
        ..drawRect(Rect.fromLTRB(a.left, y, a.right, y + dick * 0.5), Paint()..color = const Color(0x66000000));
    }
    c.restore();
  }

  /// Der Zettel, auf dem steht, was gesucht wird.
  static void zettel(Canvas c, Schreiberplan p, String text, int nummer, int alle) {
    final m = p.m, s = Stift(c, 140 + nummer), r = p.zettel;
    c
      ..save()
      ..translate(r.center.dx, r.center.dy)
      ..rotate(nummer.isEven ? -0.012 : 0.014)
      ..translate(-r.center.dx, -r.center.dy);
    s
      ..papier(Path()..addRRect(RRect.fromRectAndRadius(r, Radius.circular(0.4 * m))), const Color(0xFFF7EFD9), h: 0.7 * m, fasern: 60)
      ..koerper(gedreht(eckPfad(Offset.zero, 9 * m, 2.6 * m, 0.1 * m), -0.05, Offset(r.center.dx, r.top)), const Color(0x99E8D9A8), h: 0.1 * m, kante: 0);
    final platz = Rect.fromLTRB(r.left + 2 * m, r.top + 1.8 * m, r.right - 2 * m, r.bottom - 3.4 * m);
    TextPainter satz(double gross) => TextPainter(
      text: TextSpan(text: text, style: TextStyle(fontFamily: MSchriftFamilie.papierHand, fontSize: gross, height: 1.08, fontWeight: FontWeight.w700, color: blei)),
      textDirection: ui.TextDirection.ltr,
      textAlign: TextAlign.center,
    )..layout(maxWidth: platz.width);
    var gross = 4.8 * m, t = satz(gross);
    while (t.height > platz.height && gross > 2.2 * m) {
      t.dispose();
      t = satz(gross *= 0.95);
    }
    t.paint(c, Offset(platz.center.dx - t.width / 2, platz.center.dy - t.height / 2));
    t.dispose();
    for (var i = 0; i < alle; i++) {
      final o = Offset(r.center.dx + (i - (alle - 1) / 2) * 3 * m, r.bottom - 1.8 * m);
      i < nummer ? s.koerper(kreisPfad(o, 0.8 * m), fahnen[i % fahnen.length], h: 0.1 * m, kante: 0.08 * m) : s.linie(kreisPfad(o, 0.7 * m), const Color(0x884A433C), 0.2 * m);
    }
    c.restore();
  }
}
