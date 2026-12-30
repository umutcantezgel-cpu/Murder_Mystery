import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../giessen_spiel.dart';
import 'fundstuecke.dart';
import 'stift.dart';

/// Wo am Blumentopf was ist: die Erde als flache Ellipse, dahinter die Pflanze, darüber Platz für die Kanne.
class Topfplan {
  Topfplan(Rect frei) {
    final hoch = frei.height > frei.width * 0.9;
    m = hoch ? math.min(frei.width / 64, frei.height / 84) : math.min(frei.width / 96, (frei.height + frei.top * 0.6) / 56);
    rx = 26 * m;
    ry = 11.5 * m;
    mitte = Offset(frei.center.dx, frei.bottom - (hoch ? 30 : 15.5) * m);
  }

  late final double m, rx, ry;
  late final Offset mitte;

  /// Von der Erde (0/0 die Mitte, 1 der Rand) auf die Fläche und zurück.
  Offset ort(Offset o) => mitte + Offset(o.dx * rx, o.dy * ry);
  Offset erde(Offset p) => Offset((p.dx - mitte.dx) / rx, (p.dy - mitte.dy) / ry);

  Rect get boden => Rect.fromCenter(center: mitte, width: rx * 2, height: ry * 2);

  double groesse(Topffund f) => (f.angaben['gross'] is num ? (f.angaben['gross']! as num).toDouble() : 1) * 0.95 * m;

  /// Wo man einen Fund anfassen kann. Ein Schild steckt in der Erde und ragt darüber hinaus.
  Rect griff(Topffund f) {
    final g = groesse(f), b = fundstuecke[f.was] ?? fundstuecke['knopf']!, o = ort(f.ort);
    return Rect.fromCenter(center: f.schief ? o - Offset(0, b.hoehe * 0.45 * g) : o, width: math.max(b.breite * g, 5 * m), height: math.max(b.hoehe * g, 5 * m));
  }
}

/// Eine Tomate im Tontopf, an einem Morgen im Garten, und die Gießkanne dazu.
abstract final class Blumentopf {
  static const _ton = Color(0xFFB4623C), _trocken = Color(0xFFA98D6C), _nass = Color(0xFF3B2618), _zink = Color(0xFF8FA3A6);

  // --- Was stillsteht ------------------------------------------------------------

  static void raum(Canvas c, Size g, Topfplan p) {
    final z = MaterialZufall(83), m = p.m, wiese = p.mitte.dy - p.ry * (g.height > g.width ? 1.9 : 1.3);
    // Hecke im Morgenlicht, unscharf.
    c.drawRect(Rect.fromLTRB(0, 0, g.width, wiese + 1), Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF8FB36A), Color(0xFF55813F), Color(0xFF33592F)]).createShader(Rect.fromLTRB(0, 0, g.width, wiese)));
    for (var i = 0; i < 150; i++) {
      final y = z.zwischen(0, wiese), r = z.zwischen(1.4, 5.5) * m, hell = 1 - y / wiese;
      c.drawCircle(
        Offset(z.zwischen(0, g.width), y),
        r,
        Paint()
          ..color = misch(const Color(0xFF2F5B2C), const Color(0xFFCFE08A), (hell * 0.7 + z.zwischen(-0.3, 0.3)).clamp(0.0, 1.0)).withValues(alpha: z.zwischen(0.14, 0.4))
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, 0.7 * m),
      );
    }
    // Die Festtafel weit hinten: ein weißes Tuch und ein paar bunte Lampions.
    final tuch = Rect.fromLTRB(g.width * 0.68, wiese - 7 * m, g.width * 1.05, wiese + 1 * m);
    c.drawRect(tuch, Paint()..color = const Color(0xCCF3EFE2)..maskFilter = MaskFilter.blur(BlurStyle.normal, 0.9 * m));
    for (var i = 0; i < 6; i++) {
      c.drawCircle(Offset(tuch.left + (i + 0.6) * tuch.width / 6, tuch.top - (i.isEven ? 0.6 : 1.2) * m), 1.5 * m, Paint()..color = [const Color(0xCCD9A050), const Color(0xCCB4623C), const Color(0xCCE9DFC8)][i % 3]..maskFilter = MaskFilter.blur(BlurStyle.normal, 0.7 * m));
    }
    // Lampions vom Vorabend an zwei Schnüren quer durch den Garten.
    for (final (n, (y0, y1)) in const [(0.3, 0.44), (0.62, 0.5)].indexed) {
      Offset schnur(double x) => Offset(g.width * x, wiese * (ui.lerpDouble(y0, y1, x)! + 0.16 * math.sin(x * math.pi)));
      final weg = Path()..moveTo(0, wiese * y0);
      for (var i = 1; i <= 20; i++) {
        weg.lineTo(schnur(i / 20).dx, schnur(i / 20).dy);
      }
      c.drawPath(weg, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.35 * m..color = const Color(0x7722331C)..maskFilter = MaskFilter.blur(BlurStyle.normal, 0.35 * m));
      final viele = (g.width / (13 * m)).round().clamp(4, 12);
      for (var i = 0; i < viele; i++) {
        final o = schnur((i + (n == 0 ? 0.35 : 0.7)) / viele) + Offset(0, 2.4 * m), f = const [Color(0xFFF2B23E), Color(0xFFE8776B), Color(0xFF7CC3C9), Color(0xFFF3E3B4)][(i + n) % 4];
        c
          ..drawCircle(o, 3.6 * m, Paint()..color = f.withValues(alpha: 0.28)..maskFilter = MaskFilter.blur(BlurStyle.normal, 1.8 * m))
          ..drawOval(Rect.fromCenter(center: o, width: 4.2 * m, height: 4.8 * m), Paint()..color = f.withValues(alpha: 0.86)..maskFilter = MaskFilter.blur(BlurStyle.normal, 0.55 * m));
      }
    }
    // Sonne, die schräg hereinfällt.
    for (var i = 0; i < 4; i++) {
      final x = g.width * (-0.1 + i * 0.24);
      c.drawPath(vieleck([Offset(x, -1), Offset(x + 9 * m, -1), Offset(x + 34 * m, g.height), Offset(x + 14 * m, g.height)]), Paint()..color = const Color(0x14FFF3C4)..maskFilter = MaskFilter.blur(BlurStyle.normal, 1.6 * m));
    }
    // Wiese mit Tau.
    c.drawRect(Rect.fromLTRB(0, wiese, g.width, g.height), Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF6F9A49), Color(0xFF3F6B33), Color(0xFF274A28)]).createShader(Rect.fromLTRB(0, wiese, g.width, g.height)));
    for (var i = 0; i < 520; i++) {
      final k = z.naechste(), y = wiese + (g.height - wiese) * k * k, l = (1 + 2.6 * k) * m, x = z.zwischen(0, g.width);
      c.drawPath(
        Path()
          ..moveTo(x, y)
          ..quadraticBezierTo(x + z.zwischen(-0.4, 0.4) * m, y - l * 0.6, x + z.zwischen(-0.9, 0.9) * m, y - l),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = (0.16 + 0.16 * k) * m
          ..color = misch(const Color(0xFF9CC25E), const Color(0xFF2C5429), z.naechste()).withValues(alpha: 0.75),
      );
      if (i % 13 == 0) c.drawCircle(Offset(x, y - l), 0.2 * m, Paint()..color = const Color(0xB3FFFFFF));
    }
    _topf(c, p);
    // Der Rand des Bildes wird dunkel, dort stehen die Wörter.
    c
      ..drawRect(Rect.fromLTRB(0, 0, g.width, 13 * m), Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xCC0D1A10), Color(0x000D1A10)]).createShader(Rect.fromLTRB(0, 0, g.width, 13 * m)))
      ..drawRect(Rect.fromLTRB(0, g.height - 12 * m, g.width, g.height), Paint()..shader = const LinearGradient(begin: Alignment.bottomCenter, end: Alignment.topCenter, colors: [Color(0xB30D1A10), Color(0x000D1A10)]).createShader(Rect.fromLTRB(0, g.height - 12 * m, g.width, g.height)));
  }

  static void _topf(Canvas c, Topfplan p) {
    final m = p.m, o = p.mitte, a = p.rx + 3.2 * m, b = p.ry + 2.1 * m, unten = o.dy + 30 * m;
    c.drawOval(Rect.fromCenter(center: Offset(o.dx + 5 * m, unten), width: a * 2.1, height: 10 * m), Paint()..color = const Color(0x88101C0C)..maskFilter = MaskFilter.blur(BlurStyle.normal, 2 * m));
    final licht = const LinearGradient(colors: [Color(0xFFCF8257), _ton, Color(0xFF8A4427), Color(0xFF5E2C1A)], stops: [0.04, 0.4, 0.8, 1]).createShader(Rect.fromLTRB(o.dx - a, 0, o.dx + a, 1));
    // Körper, darüber der dicke Rand.
    final koerper = Path()
      ..moveTo(o.dx - a * 0.93, o.dy + 3 * m)
      ..lineTo(o.dx - a * 0.74, unten)
      ..quadraticBezierTo(o.dx, unten + b * 0.7, o.dx + a * 0.74, unten)
      ..lineTo(o.dx + a * 0.93, o.dy + 3 * m)
      ..close();
    c.drawPath(koerper, Paint()..shader = licht);
    final kragen = Path()
      ..moveTo(o.dx - a, o.dy)
      ..lineTo(o.dx - a * 0.98, o.dy + 5.6 * m)
      ..arcToPoint(Offset(o.dx + a * 0.98, o.dy + 5.6 * m), radius: Radius.elliptical(a, b), clockwise: false)
      ..lineTo(o.dx + a, o.dy)
      ..arcToPoint(Offset(o.dx - a, o.dy), radius: Radius.elliptical(a, b))
      ..close();
    c
      ..drawPath(kragen.shift(Offset(0, 1.4 * m)), Paint()..color = const Color(0x66200C04)..maskFilter = MaskFilter.blur(BlurStyle.normal, 0.8 * m))
      ..drawPath(kragen, Paint()..shader = licht);
    // Kalk und Moos auf dem Ton.
    final z = MaterialZufall(17);
    c
      ..save()
      ..clipPath(Path.from(kragen)..addPath(koerper, Offset.zero));
    for (var i = 0; i < 60; i++) {
      final w = z.zwischen(0.1, math.pi - 0.1), q = Offset(o.dx + math.cos(w) * a * 0.96, o.dy + math.sin(w) * b + z.zwischen(0, 22) * m);
      c.drawOval(Rect.fromCenter(center: q, width: z.zwischen(0.6, 3.6) * m, height: z.zwischen(0.4, 1.6) * m), Paint()..color = (i % 4 == 0 ? const Color(0xFF6B7A3E) : const Color(0xFFE8D2B8)).withValues(alpha: z.zwischen(0.05, 0.2)));
    }
    c.restore();
    // Oben auf dem Rand, und innen geht es hinunter zur Erde.
    final oben = Rect.fromCenter(center: o, width: a * 2, height: b * 2), innen = Rect.fromCenter(center: o, width: p.rx * 2 + 0.8 * m, height: p.ry * 2 + 0.6 * m);
    c
      ..drawOval(oben, Paint()..shader = const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFE2A07A), Color(0xFFC0714A), Color(0xFF97502F)]).createShader(oben))
      ..drawOval(oben.deflate(0.25 * m), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.3 * m..color = const Color(0x55FFE2C8))
      ..drawOval(innen, Paint()..color = const Color(0xFF3A1D10));
  }

  /// Die Erde von oben, in ihrem Rechteck: hart und rissig oder dunkel und satt.
  static void erde(Canvas c, Size g, double m, {required bool nass}) {
    final r = Offset.zero & g, s = Stift(c, 29), z = MaterialZufall(29);
    c.drawRect(r, Paint()..color = nass ? _nass : _trocken);
    for (var i = 0; i < 26; i++) {
      s.hauch(Offset(z.zwischen(0, g.width), z.zwischen(0, g.height)), z.zwischen(2, 7) * m, (i.isEven ? const Color(0xFFFFE9C0) : const Color(0xFF20120A)).withValues(alpha: nass ? 0.07 : 0.12));
    }
    if (!nass) {
      // Risse wie in einem alten Keks: Felder, die sich voneinander gelöst haben.
      for (var k = 0; k < 26; k++) {
        var o = Offset(z.zwischen(0, g.width), z.zwischen(0, g.height));
        var w = z.zwischen(0, math.pi * 2);
        final riss = Path()..moveTo(o.dx, o.dy);
        for (var i = 0; i < 6; i++) {
          w += z.zwischen(-0.8, 0.8);
          o += Offset(math.cos(w), math.sin(w) * 0.45) * z.zwischen(1.2, 3) * m;
          riss.lineTo(o.dx, o.dy);
        }
        s
          ..linie(riss.shift(Offset(0, 0.22 * m)), const Color(0x66FFEBC8), 0.2 * m)
          ..linie(riss, const Color(0xCC4A3020), z.zwischen(0.16, 0.4) * m);
      }
    }
    for (var i = 0; i < 900; i++) {
      final q = Offset(z.zwischen(0, g.width), z.zwischen(0, g.height)), d = z.zwischen(0.12, 0.55) * m, hell = z.naechste();
      c
        ..drawOval(Rect.fromCenter(center: q + Offset(0.08 * m, 0.12 * m), width: d * 1.3, height: d * 0.8), Paint()..color = const Color(0x55140A04))
        ..drawOval(Rect.fromCenter(center: q, width: d * 1.2, height: d * 0.7), Paint()..color = nass ? misch(const Color(0xFF2A1A10), const Color(0xFF6B4A32), hell) : misch(const Color(0xFF7C6247), const Color(0xFFCDB592), hell));
    }
    // Steinchen und Fasern bleiben, was sie sind.
    for (var i = 0; i < 34; i++) {
      final q = Offset(z.zwischen(0, g.width), z.zwischen(0, g.height)), d = z.zwischen(0.5, 1.3) * m;
      s.koerper(ovalPfad(q, d * 1.3, d * 0.8), misch(const Color(0xFF8E877C), const Color(0xFFD6CDBE), z.naechste()), h: 0.12 * m, kante: 0);
      if (nass) c.drawOval(Rect.fromCenter(center: q - Offset(d * 0.2, d * 0.16), width: d * 0.36, height: d * 0.16), Paint()..color = const Color(0x99FFFFFF));
    }
  }

  /// Ein einzelnes Blättchen, die Spitze nach rechts, 10 lang und 6 breit, um den Stiel bei 0/0.
  static void blaettchen(Canvas c) {
    final p = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(0.8, -2.4, 2.6, -2.3)
      ..lineTo(3, -2.9)
      ..quadraticBezierTo(4.6, -2.9, 5.3, -2.1)
      ..lineTo(5.9, -2.4)
      ..quadraticBezierTo(7.4, -1.9, 7.9, -1.2)
      ..lineTo(8.5, -1.2)
      ..quadraticBezierTo(9.4, -0.5, 10, 0)
      ..quadraticBezierTo(9.4, 0.6, 8.4, 1.3)
      ..lineTo(7.8, 1.3)
      ..quadraticBezierTo(7.2, 2, 5.8, 2.5)
      ..lineTo(5.2, 2.2)
      ..quadraticBezierTo(4.4, 3, 2.8, 2.9)
      ..lineTo(2.5, 2.3)
      ..quadraticBezierTo(0.8, 2.3, 0, 0)
      ..close();
    c
      ..drawPath(p, Paint()..shader = const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF93C765), Color(0xFF5B9A41), Color(0xFF2F6A2E)]).createShader(p.getBounds()))
      ..save()
      ..clipPath(p)
      ..drawRect(const Rect.fromLTRB(0, 0, 10, 4), Paint()..color = const Color(0x2A0E3312));
    final ader = Paint()..style = PaintingStyle.stroke..strokeWidth = 0.16..color = const Color(0x99CDE59A);
    for (var i = 1; i < 6; i++) {
      final x = i * 1.5;
      c
        ..drawLine(Offset(x, 0), Offset(x + 1.3, -2.2), ader)
        ..drawLine(Offset(x, 0), Offset(x + 1.3, 2.2), ader);
    }
    c
      ..drawLine(Offset.zero, const Offset(9.6, 0), ader..strokeWidth = 0.28)
      ..restore()
      ..drawPath(p, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.14..color = const Color(0x88183E1A));
  }

  /// Die Gießkanne aus Zink. Die Brause liegt bei 0/0 und zeigt nach links unten, die Kanne steht rechts davon.
  static void kanne(Canvas c) {
    final s = Stift(c, 5);
    // Bügel hinten und oben.
    s.strang(Path()..moveTo(15.4, -4.6)..cubicTo(17, -11, 27.4, -10.4, 28, -2)..cubicTo(28.6, 2.6, 27.4, 5.4, 25.4, 6.8), const Color(0xFF6E8286), 1.15, h: 0.3);
    // Rohr zur Brause, mit einer Strebe.
    s.metall(Path()..moveTo(1.2, 0.4)..lineTo(2.2, -1.2)..lineTo(14.4, 6.4)..lineTo(13.6, 9)..close(), _zink, h: 0.4);
    s.strang(Path()..moveTo(8.2, 3.6)..lineTo(13.8, -3.2), const Color(0xFF6E8286), 0.7, h: 0.2);
    final bauch = Path()
      ..moveTo(13.4, -4)
      ..lineTo(13, 10.6)
      ..quadraticBezierTo(19.2, 13, 25.6, 10.6)
      ..lineTo(25.2, -4)
      ..quadraticBezierTo(19.4, -2, 13.4, -4)
      ..close();
    s.metall(bauch, _zink, h: 0.8);
    c
      ..save()
      ..clipPath(bauch);
    for (final y in const [-1.0, 7.6]) {
      s.linie(Path()..moveTo(12, y)..quadraticBezierTo(19.4, y + 2.3, 27, y), const Color(0x88435558), 0.35);
      s.linie(Path()..moveTo(12, y + 0.4)..quadraticBezierTo(19.4, y + 2.7, 27, y + 0.4), const Color(0x88E8F2F2), 0.2);
    }
    // Eine Beule und ein Rest gelbe Farbe.
    s
      ..hauch(const Offset(22, 4), 2.2, const Color(0x55FFFFFF))
      ..hauch(const Offset(16.6, 5.4), 1.6, const Color(0x44304044));
    c.restore();
    // Oben offen, halb abgedeckt.
    s.metall(ovalPfad(const Offset(19.3, -4), 11.9, 3.6), ton(_zink, 0.14), h: 0);
    c.drawOval(Rect.fromCenter(center: const Offset(19.9, -3.8), width: 9.4, height: 2.3), Paint()..color = const Color(0xFF26343A));
    s.metall(Path()..moveTo(13.6, -4.4)..quadraticBezierTo(14.6, -5.9, 19.4, -5.8)..lineTo(18.4, -2.3)..quadraticBezierTo(14.4, -2.6, 13.6, -4.4)..close(), _zink, h: 0.1);
    // Die Brause.
    s.metall(Path()..moveTo(2.6, -1.6)..lineTo(1.6, 1.2)..lineTo(-0.9, 2)..lineTo(-0.1, -2.6)..close(), ton(_zink, 0.05), h: 0.3);
    s.metall(gedreht(ovalPfad(Offset.zero, 1.3, 5.2), 0.2, const Offset(-0.5, -0.3)), const Color(0xFFC79A3F), h: 0.2);
    for (var i = 0; i < 5; i++) {
      s.kreis(Offset(-0.45 - i * 0.07 + 0.14, -2.1 + i * 0.9), 0.2, const Color(0xCC2A1C0A));
    }
  }

  // --- Was sich bewegt ----------------------------------------------------------

  static const _n = GiessSpiel.n;
  static final Uint16List _ecken = () {
    final l = <int>[];
    for (var j = 0; j + 1 < _n; j++) {
      for (var i = 0; i + 1 < _n; i++) {
        final k = j * _n + i;
        l.addAll([k, k + 1, k + _n, k + 1, k + _n + 1, k + _n]);
      }
    }
    return Uint16List.fromList(l);
  }();

  /// Wo die Punkte des Gitters liegen, auf der Fläche und im Bild der Erde.
  static (Float32List, Float32List) gitter(Topfplan p, Size bild) {
    final orte = Float32List(_n * _n * 2), im = Float32List(_n * _n * 2);
    for (var j = 0; j < _n; j++) {
      for (var i = 0; i < _n; i++) {
        final k = (j * _n + i) * 2, o = p.ort(GiessSpiel.platz(i, j));
        orte[k] = o.dx;
        orte[k + 1] = o.dy;
        im[k] = i / (_n - 1) * bild.width;
        im[k + 1] = j / (_n - 1) * bild.height;
      }
    }
    return (orte, im);
  }

  /// Nasse Erde über der trockenen, so weit das Wasser gekommen ist, und darauf, was noch steht.
  static void feucht(Canvas c, Topfplan p, GiessSpiel spiel, ui.Image nass, (Float32List, Float32List) gitter, double t) {
    final farben = Int32List(_n * _n), film = Int32List(_n * _n);
    var stehtWas = false;
    for (var k = 0; k < farben.length; k++) {
      // Am Rand zählt der nächste Punkt, der noch in der Erde liegt.
      var q = k;
      if (spiel.drin[k] == 0) {
        final i = k % _n, j = k ~/ _n, o = GiessSpiel.platz(i, j), r = o / o.distance * 0.98;
        q = ((r.dy + 1) / 2 * (_n - 1)).round() * _n + ((r.dx + 1) / 2 * (_n - 1)).round();
      }
      final w = spiel.wasser[q], n = math.min(1.0, spiel.nass[q] * 1.25 + (w > 0.004 ? 0.35 : w * 80));
      farben[k] = ((n * 255).round() << 24) | 0xFFFFFF;
      if (w > 0.006) {
        stehtWas = true;
        final a = math.min(1.0, (w - 0.006) / 0.07), hinten = 1 - (k ~/ _n) / (_n - 1);
        film[k] = Color.lerp(const Color(0xFF4C5A50), const Color(0xFFB9D3CF), hinten * 0.75)!.withValues(alpha: 0.72 * a).toARGB32();
      } else {
        film[k] = 0x006F8580;
      }
    }
    final s = ui.ImageShader(nass, TileMode.clamp, TileMode.clamp, Matrix4.identity().storage, filterQuality: FilterQuality.medium), v = ui.Vertices.raw(ui.VertexMode.triangles, gitter.$1, textureCoordinates: gitter.$2, colors: farben, indices: _ecken);
    c
      ..save()
      ..clipPath(Path()..addOval(p.boden))
      ..drawVertices(v, BlendMode.modulate, Paint()..shader = s);
    s.dispose();
    v.dispose();
    if (stehtWas) {
      final f = ui.Vertices.raw(ui.VertexMode.triangles, gitter.$1, colors: film, indices: _ecken);
      c.drawVertices(f, BlendMode.dst, Paint());
      f.dispose();
      // Der Himmel darin.
      final glanz = Paint();
      for (var i = 0; i < 16; i++) {
        final o = Offset.fromDirection(i * 2.4, math.sqrt((i + 0.5) / 16) * 0.92), k = (((o.dy + 1) / 2 * (_n - 1)).round() * _n + ((o.dx + 1) / 2 * (_n - 1)).round());
        final a = math.min(1.0, spiel.wasser[k] / 0.06) * (0.35 + 0.25 * math.sin(t * 2.2 + i * 1.7));
        if (a < 0.05) continue;
        c.drawOval(Rect.fromCenter(center: p.ort(o) + Offset(math.sin(t * 1.3 + i) * 0.4 * p.m, 0), width: (2 + i % 3) * p.m, height: 0.42 * p.m), glanz..color = Color.fromRGBO(246, 252, 250, a));
      }
    }
    c.restore();
  }

  /// Ein Klumpen, der sich auflöst: Er wird kleiner und zerfällt in drei.
  static void klumpen(Canvas c, Topfplan p, Klumpen k, ui.Image bild) {
    if (k.rest <= 0) return;
    final o = p.ort(k.ort), g = k.gross * 1.9 * p.m, auf = 1 - k.rest;
    for (final (i, w) in const [0.4, 2.6, 4.5].indexed) {
      final weit = auf * 1.8 * p.m, d = g * (i == 0 ? 1 - 0.45 * auf : 0.35 + 0.25 * k.rest);
      if (i > 0 && auf < 0.2) continue;
      c.drawImageRect(
        bild,
        Rect.fromLTWH(0, 0, bild.width.toDouble(), bild.height.toDouble()),
        Rect.fromCenter(center: o + Offset(math.cos(w), math.sin(w) * 0.5) * weit, width: d * 5, height: d * 3.6),
        Paint()
          ..filterQuality = FilterQuality.medium
          ..color = Color.fromRGBO(0, 0, 0, math.min(1, k.rest * 3)),
      );
    }
  }

  static void fund(Canvas c, Topfplan p, Topffund f, double t) {
    if (!f.frei || f.gefunden && !f.schief && f.noetig) return;
    final o = p.ort(f.ort), g = p.groesse(f), auf = f.schief ? 1.0 : Curves.easeOutBack.transform((f.seitFrei / 0.9).clamp(0.0, 1.0));
    final farbe = farbeAus(f.angaben['farbe'] is String ? f.angaben['farbe']! as String : '');
    c
      ..save()
      ..translate(o.dx, o.dy);
    if (f.schief) {
      final b = fundstuecke[f.was] ?? fundstuecke['knopf']!, gerade = Curves.easeOutBack.transform((f.seitFund / 0.7).clamp(0.0, 1.0));
      c
        ..drawOval(Rect.fromCenter(center: Offset(0.6 * g, 0.2 * g), width: 4.2 * g, height: 1.4 * g), Paint()..color = const Color(0x66140A04))
        ..rotate(-0.34 * (1 - gerade) + 0.03)
        ..scale(g)
        ..translate(0, -b.hoehe * 0.42);
      maleFundstueck(c, f.was, 3, farbe: farbe);
    } else {
      c
        ..scale(g * auf)
        ..rotate(f.imKlumpen ? 0.5 : 0);
      maleFundstueck(c, f.was, 3, farbe: farbe);
    }
    c.restore();
    // Halb steckt es noch in der Erde.
    if (f.imKlumpen) {
      c.drawPath(Stift(c, 9).klecks(o + Offset(0.6 * g, 2.5 * g), 3.4 * g, 1.2 * g, ecken: 12, unruhe: 0.2), Paint()..color = const Color(0xFF332014));
    }
    if (f.greifbar) {
      final r = p.griff(f), k = (t * 0.8) % 1;
      c.drawOval(Rect.fromCenter(center: r.center, width: r.width * (1.1 + 0.5 * k), height: r.height * (1.1 + 0.4 * k)), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.32 * p.m..color = Color.fromRGBO(255, 214, 130, (f.noetig ? 0.85 : 0.4) * math.sin(k * math.pi)));
    }
  }

  /// Die Tomate. [kraft] 0: Alles hängt. 1: Sie steht und blüht.
  static void pflanze(Canvas c, Topfplan p, double kraft, ui.Image blatt, double t) {
    final m = p.m, fuss = p.ort(const Offset(0.02, -0.5)), k = Curves.easeInOut.transform(kraft), wind = math.sin(t * 0.9) * 0.02;
    Offset stiel(double s) {
      // Schlaff neigt er sich zur Seite, satt steht er fast gerade.
      final neigt = (1 - k) * 9 * s * s + math.sin(s * 5) * 0.8, hoch = 25.5 * s - (1 - k) * 8.5 * s * s;
      return fuss + Offset(neigt + wind * 30 * s * s, -hoch) * m;
    }

    final weg = Path()..moveTo(fuss.dx, fuss.dy);
    for (var i = 1; i <= 14; i++) {
      final q = stiel(i / 14);
      weg.lineTo(q.dx, q.dy);
    }
    final gruen = Color.lerp(const Color(0xFF8C8E52), const Color(0xFF5B8F3E), k)!;
    final strich = Paint()..style = PaintingStyle.stroke..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round;
    c
      ..drawOval(Rect.fromCenter(center: fuss + Offset(0.8 * m, 0.2 * m), width: 5 * m, height: 1.8 * m), Paint()..color = const Color(0x66140A04))
      ..drawPath(weg, strich..strokeWidth = 1.25 * m..color = ton(gruen, -0.4))
      ..drawPath(weg.shift(Offset(-0.14 * m, 0)), strich..strokeWidth = 0.9 * m..color = gruen)
      ..drawPath(weg.shift(Offset(-0.34 * m, 0)), strich..strokeWidth = 0.22 * m..color = const Color(0x66E8F2B8));
    final farbe = Paint()
      ..filterQuality = FilterQuality.medium
      ..colorFilter = ColorFilter.mode(Color.lerp(const Color(0xFFD9C88E), const Color(0xFFFFFFFF), k)!, BlendMode.modulate);
    final alles = Rect.fromLTWH(0, 0, blatt.width.toDouble(), blatt.height.toDouble());
    for (final (i, s) in const [0.3, 0.42, 0.54, 0.66, 0.78, 0.9, 1.0].indexed) {
      final rechts = i.isOdd, seite = rechts ? 1.0 : -1.0, lang = (i == 6 ? 7.5 : 11.5 - (s - 0.5).abs() * 6) * m, an = stiel(s);
      // Winkel über der Waagerechten: satt nach oben, schlaff fast senkrecht hinunter.
      final hoch = ui.lerpDouble(-1.15 - 0.1 * (i % 3), i == 6 ? 1.25 : 0.42 + 0.12 * (i % 3), k)! + wind * (1 + i * 0.3), biegt = ui.lerpDouble(0.75, 0.55, k)!;
      var o = an, w = hoch;
      final rippe = Path()..moveTo(o.dx, o.dy);
      final orte = <(Offset, double)>[];
      for (var j = 1; j <= 8; j++) {
        w -= biegt / 8;
        o += Offset(math.cos(w) * seite, -math.sin(w)) * (lang / 8);
        rippe.lineTo(o.dx, o.dy);
        orte.add((o, w));
      }
      c.drawPath(rippe, strich..strokeWidth = 0.42 * m..color = gruen);
      void blaettchenBei(Offset o, double w, double g, double klappt) {
        c
          ..save()
          ..translate(o.dx, o.dy)
          ..scale(seite, 1)
          ..rotate(-w)
          ..scale(g, g * klappt)
          ..drawImageRect(blatt, alles, const Rect.fromLTRB(-0.5, -3.5, 10.5, 3.5), farbe)
          ..restore();
      }

      final faltet = ui.lerpDouble(0.78, 1, k)!;
      for (final (n, (j, g)) in const [(2, 0.36), (4, 0.46), (6, 0.42)].indexed) {
        final (q, r) = orte[j];
        final gross = g * lang / 10 * (1 + 0.08 * math.sin(i * 3.0 + n));
        // Schlaff hängen beide Hälften nach unten, satt stehen sie ab.
        blaettchenBei(q, r + ui.lerpDouble(0.5, 0.95, k)!, gross, faltet);
        blaettchenBei(q, r - ui.lerpDouble(0.35, 0.95, k)!, gross, faltet);
      }
      blaettchenBei(orte.last.$1, orte.last.$2, 0.6 * lang / 10, faltet);
    }
    // Eine Rispe mit drei Tomaten. Die unterste ist schon rot.
    final an = stiel(0.6), r = Path()..moveTo(an.dx, an.dy)..quadraticBezierTo(an.dx + 4 * m, an.dy + (0.5 - k) * m, an.dx + 5 * m, an.dy + 5.5 * m);
    c.drawPath(r, strich..strokeWidth = 0.4 * m..color = gruen);
    for (final (i, (dx, dy, d)) in const [(3.3, 2.2, 1.5), (5.9, 4.2, 1.75), (4.6, 7.0, 2.1)].indexed) {
      final q = an + Offset(dx, dy) * m, f = [const Color(0xFF9DB04A), const Color(0xFFE09A3C), const Color(0xFFD2402E)][i];
      c
        ..drawCircle(q, d * m, Paint()..shader = ui.Gradient.radial(q - Offset(0.5, 0.6) * d * m, d * 1.9 * m, [ton(f, 0.4), f, ton(f, -0.45)], const [0, 0.45, 1]))
        ..drawCircle(q - Offset(0.4, 0.45) * d * m, 0.24 * d * m, Paint()..color = const Color(0xAAFFFFFF));
      for (var z = 0; z < 5; z++) {
        c.drawLine(q - Offset(0, d * 0.86 * m), q - Offset(math.cos(z * 1.25 + 0.3) * 0.75, 0.86 + math.sin(z * 1.25 + 0.3) * 0.2) * d * m, strich..strokeWidth = 0.26 * m..color = const Color(0xFF4C7A3A));
      }
    }
    // Ist sie satt, geht oben eine Blüte auf.
    final bluete = ((kraft - 0.8) / 0.2).clamp(0.0, 1.0);
    if (bluete > 0) {
      final q = stiel(0.95) + Offset(-2.6, -1.6) * m, g = Curves.easeOutBack.transform(bluete) * m;
      final gelb = Path();
      for (var i = 0; i < 6; i++) {
        final w = i * math.pi / 3 + 0.2;
        gelb
          ..moveTo(q.dx, q.dy)
          ..quadraticBezierTo(q.dx + math.cos(w - 0.4) * 1.4 * g, q.dy + math.sin(w - 0.4) * 1.4 * g, q.dx + math.cos(w) * 2.3 * g, q.dy + math.sin(w) * 2.3 * g)
          ..quadraticBezierTo(q.dx + math.cos(w + 0.4) * 1.4 * g, q.dy + math.sin(w + 0.4) * 1.4 * g, q.dx, q.dy);
      }
      c
        ..drawPath(gelb, Paint()..color = const Color(0xFFF4D03C))
        ..drawCircle(q, 0.6 * g, Paint()..color = const Color(0xFFD99A1E));
    }
  }

  /// Der Schleier aus der Brause bei [von] bis [nach] und das Spritzen dort.
  static void strahl(Canvas c, Topfplan p, Offset von, Offset nach, double strom, double t, {required bool trifft}) {
    final m = p.m, faeden = Path();
    // Ein feiner Schleier, darin die einzelnen Fäden.
    c.drawPath(
      Path()
        ..moveTo(von.dx - 0.3 * m, von.dy - 2 * m)
        ..quadraticBezierTo(nach.dx + (von.dx - nach.dx) * 0.2, von.dy, nach.dx - 2.8 * m, nach.dy)
        ..quadraticBezierTo(nach.dx, nach.dy + 1.4 * m, nach.dx + 2.8 * m, nach.dy)
        ..quadraticBezierTo(von.dx + (nach.dx - von.dx) * 0.1, von.dy + 4 * m, von.dx + 0.3 * m, von.dy + 2 * m)
        ..close(),
      Paint()..color = Color.fromRGBO(205, 228, 234, 0.2 * strom),
    );
    for (var i = 0; i < 17; i++) {
      final a = von + Offset((i % 3 - 1) * 0.3, (i - 8) * 0.24) * m, b = nach + Offset(math.cos(i * 2.4) * 2.7, math.sin(i * 2.4) * 1.1) * m;
      Offset bei(double q) => Offset(ui.lerpDouble(a.dx, b.dx, 1 - (1 - q) * (1 - q) * 0.6 - (1 - q) * 0.4)!, ui.lerpDouble(a.dy, b.dy, q * q * 0.6 + q * 0.4)!);
      for (var j = 0; j < 2; j++) {
        final q = (t * 2.4 + i * 0.37 + j / 2) % 1, x = bei(q), y = bei(math.min(1, q + 0.24));
        faeden
          ..moveTo(x.dx, x.dy)
          ..lineTo(y.dx, y.dy);
      }
    }
    c
      ..drawPath(faeden, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.24 * m..color = Color.fromRGBO(196, 222, 230, 0.7 * strom))
      ..drawPath(faeden.shift(Offset(-0.06 * m, 0)), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.1 * m..color = Color.fromRGBO(255, 255, 255, 0.85 * strom));
    for (var i = 0; i < 5; i++) {
      final q = (t * 1.9 + i / 5) % 1, o = nach + Offset(math.cos(i * 2.1) * 2.2, math.sin(i * 2.1) * 0.9) * m;
      if (trifft) c.drawOval(Rect.fromCenter(center: o, width: 4.6 * q * m, height: 2 * q * m), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.18 * m..color = Color.fromRGBO(240, 250, 250, 0.7 * (1 - q) * strom));
      c.drawCircle(o + Offset((i - 2) * 1.1 * q, -3.2 * math.sin(q * math.pi)) * m, 0.24 * m, Paint()..color = Color.fromRGBO(235, 248, 250, 0.9 * (1 - q) * strom));
    }
  }

  /// Was über den Rand gelaufen ist, zieht dunkle Bahnen über den Ton.
  static void bahnen(Canvas c, Topfplan p, double ueber) {
    if (ueber < 0.3) return;
    final m = p.m, a = p.rx + 3.2 * m, b = p.ry + 2.1 * m, wie = math.min(1.0, ueber / 18);
    final farbe = Paint()..color = const Color(0x55331509), glanz = Paint()..color = const Color(0x33FFFFFF);
    for (final (i, w) in const [1.9, 1.2, 2.5, 0.75, 1.55].indexed) {
      final l = ((wie * 5 - i * 0.7).clamp(0.0, 1.0)) * (9 + 4 * math.sin(i * 2.0)) * m, d = (0.9 + 0.35 * (i % 3)) * m;
      if (l <= 0) continue;
      final o = p.mitte + Offset(math.cos(w) * a * 0.985, math.sin(w) * b);
      c
        ..drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(o.dx - d / 2, o.dy - 1.4 * m, d, l + 1.4 * m), Radius.circular(d / 2)), farbe)
        ..drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(o.dx - d * 0.22, o.dy, d * 0.16, l * 0.8), Radius.circular(d * 0.08)), glanz);
    }
  }
}
