import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../trocknen_spiel.dart';
import 'stift.dart';

/// Wo im Salonwagen Ofen, Hut, Fenster und die vier Köpfe stehen, denen er passen könnte.
class Ofenplan {
  Ofenplan(Rect frei, Size g) {
    if (frei.height > frei.width * 0.9) {
      m = math.min(frei.width / 52, frei.height / 86);
      hut = Offset(frei.center.dx + 6.5 * m, frei.top + 45 * m);
      r = 13 * m;
      ofen = Rect.fromLTRB(-9 * m, hut.dy - 27 * m, frei.center.dx - 14 * m, g.height + 4);
      fenster = Rect.fromLTWH(frei.center.dx - 9 * m, frei.top + 0.5 * m, 34 * m, 24 * m);
      bord = Rect.fromLTWH(frei.center.dx - 11 * m, frei.top + 74 * m, 37 * m, 1.6 * m);
    } else {
      m = math.min(frei.width / 104, frei.height / 46);
      hut = Offset(frei.center.dx - 8 * m, frei.top + 21 * m);
      r = 12.5 * m;
      ofen = Rect.fromLTRB(hut.dx - 47 * m, hut.dy - 25 * m, hut.dx - 21 * m, g.height + 4);
      fenster = Rect.fromLTWH(hut.dx + 23 * m, frei.top, 34 * m, 23 * m);
      bord = Rect.fromLTWH(hut.dx + 21 * m, frei.top + 38 * m, 38 * m, 1.6 * m);
    }
  }

  late final double m, r;
  late final Offset hut;
  late final Rect ofen, fenster, bord;

  /// Die Mitte der offenen Ofentür. Von hier kommt die Hitze.
  Offset get glut => Offset(ofen.right - 1.5 * m, hut.dy + 2 * m);

  /// Wo der Kopf [i] auf dem Bord steht.
  Offset kopf(int i) => Offset(bord.left + bord.width * (i + 0.5) / 4, bord.top);
}

/// Ein Glockenhut, ein gusseiserner Ofen, ein Fenster, vor dem es schneit.
abstract final class Ofenbild {
  static const _filz = Color(0xFF3E9A78), _nass = Color(0xFF12382B), _braun = Color(0xFF6B4526), _band = Color(0xFFE8D3A2), _messing = Color(0xFFC9A04A), _eisen = Color(0xFF2B2D31);

  // ---------------------------------------------------------------- Der Hut

  /// Oben rund, darum dort enger.
  static final _hoehen = [for (var i = 0; i < 11; i++) -0.2 - 0.96 * math.cos(math.pi / 2 * i / 11), -0.2, 0.0, 0.18, 0.36, 0.42, 0.5, 0.57, 0.64];

  /// Wie weit der Hut in der Höhe [y] ist, alles in Teilen von [Ofenplan.r].
  static double _weite(double y) => y < -0.2
      ? 0.86 * math.sqrt(math.max(0, 1 - math.pow((y + 0.2) / 0.96, 2)))
      : y < 0.36
      ? 0.86 + 0.06 * (y + 0.2) / 0.56
      : 0.92 + 0.3 * math.pow((y - 0.36) / 0.28, 1.3);

  /// So weit schaut man von oben darauf.
  static const _kipp = 0.13;

  static Offset _punkt(double a, double y, [double f = 1]) {
    final w = _weite(y) * f;
    return Offset(w * math.sin(a), y + _kipp * w * math.cos(a));
  }

  /// Zeichnet den Hut mit der Mitte bei [o]. [nass], [braun] und [heiss] gehören zu seinen Seiten.
  static void hut(Canvas c, Offset o, double r, double winkel, {required List<double> nass, required List<double> braun, required double glut}) {
    const n = TrocknenSpiel.seiten, spalten = 34;
    double von(List<double> l, double a) {
      final x = ((a - winkel) / (2 * math.pi) * n) % n, i = x.floor() % n;
      return l[i] + (l[(i + 1) % n] - l[i]) * (x - x.floor());
    }

    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(r);
    // Innen ist er dunkel; man sieht nur die hintere Kante der Krempe.
    final krempe = Path();
    for (var i = 0; i <= 40; i++) {
      final p = _punkt(i / 40 * 2 * math.pi, _hoehen.last);
      i == 0 ? krempe.moveTo(p.dx, p.dy) : krempe.lineTo(p.dx, p.dy);
    }
    c.drawPath(krempe..close(), Paint()..color = const Color(0xFF0D211A));
    final reihen = _hoehen.length;
    final orte = Float32List((spalten + 1) * reihen * 2), farben = Int32List((spalten + 1) * reihen), ecken = Uint16List(spalten * (reihen - 1) * 6);
    var k = 0;
    for (var j = 0; j < reihen; j++) {
      final y = _hoehen[j], tief = (y + 1.16) / 1.8;
      for (var i = 0; i <= spalten; i++) {
        final a = -math.pi / 2 - 0.12 + (math.pi + 0.24) * i / spalten, p = _punkt(a, y), q = (spalten + 1) * j + i;
        orte[q * 2] = p.dx;
        orte[q * 2 + 1] = p.dy;
        // Das Wasser sinkt nach unten: Oben wird er zuerst trocken.
        final w = ((von(nass, a) - (1 - tief) * 0.7) / 0.26).clamp(0.0, 1.0), b = von(braun, a);
        var f = misch(misch(_filz, _braun, b * 0.75), _nass, w);
        // Von vorn das Licht im Wagen, von links das Feuer.
        final licht = 0.42 + 0.5 * math.max(0, math.cos(a - 0.35)) + 0.12 * (1 - tief), feuer = math.pow(math.max(0, math.cos(a + math.pi / 2 - 0.35)), 1.4) * glut;
        f = ton(misch(const Color(0xFF07130F), f, licht.clamp(0.0, 1.0)), w * 0.02);
        f = misch(f, const Color(0xFFFFA04A), (0.42 * feuer).clamp(0.0, 0.62));
        farben[q] = f.toARGB32();
      }
    }
    for (var j = 0; j < reihen - 1; j++) {
      for (var i = 0; i < spalten; i++) {
        final a = (spalten + 1) * j + i, b = a + spalten + 1;
        for (final e in [a, a + 1, b, a + 1, b + 1, b]) {
          ecken[k++] = e;
        }
      }
    }
    final v = ui.Vertices.raw(ui.VertexMode.triangles, orte, colors: farben, indices: ecken);
    c.drawVertices(v, BlendMode.dst, Paint());
    v.dispose();
    // Nasser Filz glänzt.
    c.drawPath(
      Path()..moveTo(-0.3, -0.98)..quadraticBezierTo(-0.62, -0.72, -0.64, -0.3),
      Paint()..style = PaintingStyle.stroke..strokeWidth = 0.09..strokeCap = StrokeCap.round..color = Color.fromRGBO(255, 255, 255, 0.1 + 0.18 * (nass.reduce((a, b) => a + b) / n))..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.05),
    );
    _ripsband(c, winkel);
    // Naht am Rand.
    final rand = Path();
    for (var i = 0; i <= 30; i++) {
      final p = _punkt(-math.pi / 2 + math.pi * i / 30, _hoehen.last);
      i == 0 ? rand.moveTo(p.dx, p.dy) : rand.lineTo(p.dx, p.dy);
    }
    c.drawPath(rand, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.035..color = const Color(0xAA0B1F18));
    c.restore();
  }

  static void _ripsband(Canvas c, double winkel) {
    const oben = 0.06, unten = 0.3;
    final p = Path();
    for (var i = 0; i <= 24; i++) {
      final q = _punkt(-math.pi / 2 + math.pi * i / 24, oben, 1.015);
      i == 0 ? p.moveTo(q.dx, q.dy) : p.lineTo(q.dx, q.dy);
    }
    for (var i = 24; i >= 0; i--) {
      final q = _punkt(-math.pi / 2 + math.pi * i / 24, unten, 1.015);
      p.lineTo(q.dx, q.dy);
    }
    p.close();
    c.drawPath(p, Paint()..shader = const LinearGradient(colors: [Color(0xFFF0B25E), _band, Color(0xFFF2E3BC), Color(0xFF8D7A50)], stops: [0, 0.25, 0.6, 1]).createShader(const Rect.fromLTRB(-0.95, 0, 0.95, 1)));
    for (var i = 0; i < 48; i++) {
      final a = winkel + i * 2 * math.pi / 48;
      if (math.cos(a) < 0.05) continue;
      c.drawLine(_punkt(a, oben + 0.015, 1.016), _punkt(a, unten - 0.015, 1.016), Paint()..strokeWidth = 0.014..color = const Color(0x336B5320));
    }
    // Eine Stoffblume mit zwei Blättern, gegenüber die Schleife.
    final blume = math.cos(winkel + 0.7), schleife = math.cos(winkel + 0.7 + math.pi);
    if (blume > -0.05) {
      final o = _punkt(winkel + 0.7, 0.16, 1.06);
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..scale(math.max(0.12, blume), 1);
      final s = Stift(c, 5);
      for (final x in const [-1.0, 1.0]) {
        s.koerper(gedreht(ovalPfad(Offset.zero, 0.34, 0.16), x * 0.5, Offset(x * 0.26, 0.12)), const Color(0xFF6E8F4A), h: 0.02, kante: 0.01);
      }
      for (var i = 0; i < 6; i++) {
        s.koerper(kreisPfad(Offset.fromDirection(i * math.pi / 3, 0.13), 0.115), const Color(0xFFF3E9D2), h: 0.015, kante: 0.01, tief: 0.14);
      }
      s.koerper(kreisPfad(Offset.zero, 0.08), const Color(0xFFE0B03E), h: 0.01, kante: 0.01);
      c.restore();
    }
    if (schleife > -0.05) {
      final o = _punkt(winkel + 0.7 + math.pi, 0.17, 1.05);
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..scale(math.max(0.12, schleife), 1);
      final s = Stift(c, 6);
      for (final x in const [-1.0, 1.0]) {
        s
          ..koerper(vieleck([Offset.zero, Offset(x * 0.1, 0.36), Offset(x * 0.22, 0.3)]), const Color(0xFFCBB47E), h: 0.015, kante: 0.01)
          ..koerper(Path()..moveTo(0, 0)..cubicTo(x * 0.14, -0.22, x * 0.36, -0.2, x * 0.34, 0)..cubicTo(x * 0.36, 0.18, x * 0.14, 0.14, 0, 0), _band, h: 0.02, kante: 0.01);
      }
      s.koerper(eckPfad(Offset.zero, 0.1, 0.16, 0.03), const Color(0xFFD9C288), h: 0.01, kante: 0.01);
      c.restore();
    }
  }

  // ---------------------------------------------------------------- Der Wagen

  /// Alles, was sich nicht bewegt. Das Fenster bleibt ein Loch.
  static void wagen(Canvas c, Size g, Ofenplan p) {
    final s = Stift(c, 31), z = MaterialZufall(31), m = p.m, alles = Offset.zero & g;
    final scheibe = RRect.fromRectAndRadius(p.fenster.deflate(2.4 * m), Radius.circular(1.4 * m));
    c
      ..save()
      ..clipPath(Path()..fillType = PathFillType.evenOdd..addRect(alles)..addRRect(scheibe));
    c.drawRect(alles, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF6A3F25), Color(0xFF57321D), Color(0xFF2B170D)]).createShader(alles));
    // Poliertes Holz mit Messinglinien, wie es sich für einen Salonwagen gehört.
    final weit = 17 * m;
    for (var x = p.hut.dx % weit - weit; x < g.width; x += weit) {
      final feld = RRect.fromRectAndRadius(Rect.fromLTRB(x + 1.3 * m, p.fenster.top - 6 * m, x + weit - 1.3 * m, p.bord.top + 6 * m), Radius.circular(1.2 * m));
      c.drawRRect(feld, Paint()..shader = LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [ton(const Color(0xFF7D4C2D), 0.05), const Color(0xFF643A22), const Color(0xFF532E1A)]).createShader(feld.outerRect));
      c
        ..save()
        ..clipRRect(feld);
      for (var i = 0; i < 11; i++) {
        final u = x + z.zwischen(1, weit / m - 1) * m;
        s.linie(Path()..moveTo(u, feld.top)..cubicTo(u + z.zwischen(-3, 3) * m, feld.top + feld.height * 0.3, u + z.zwischen(-3, 3) * m, feld.top + feld.height * 0.7, u + z.zwischen(-1, 1) * m, feld.bottom), Color.fromRGBO(40, 16, 4, z.zwischen(0.06, 0.2)), 0.3 * m);
      }
      c.restore();
      s
        ..linie(Path()..addRRect(feld), const Color(0x77241008), 0.5 * m)
        ..linie(Path()..addRRect(feld.deflate(1.1 * m)), _messing.withValues(alpha: 0.55), 0.22 * m);
    }
    c.restore();
    // Der Fensterrahmen, daneben ein Vorhang.
    s
      ..linie(Path()..addRRect(scheibe.inflate(1.2 * m)), const Color(0xFF3B2012), 2.4 * m)
      ..linie(Path()..addRRect(scheibe.inflate(0.3 * m)), _messing, 0.5 * m);
    final v = p.fenster;
    final stoff = Path()..moveTo(v.right - 8 * m, v.top + 1 * m)..cubicTo(v.right - 7 * m, v.top + 9 * m, v.right - 5.4 * m, v.top + 13 * m, v.right - 3 * m, v.top + 15 * m)..quadraticBezierTo(v.right - 5 * m, v.top + 20 * m, v.right - 4.4 * m, v.bottom + 1.5 * m)..lineTo(v.right + 1.5 * m, v.bottom + 1.5 * m)..lineTo(v.right + 1.5 * m, v.top + 1 * m)..close();
    s.koerper(stoff, const Color(0xFF3B5A6E), h: 0.6 * m, tief: 0.4);
    for (var i = 0; i < 4; i++) {
      s.linie(Path()..moveTo(v.right - (6 - i * 1.9) * m, v.top + 1.4 * m)..quadraticBezierTo(v.right - (3.2 - i * 1.1) * m, v.top + 11 * m, v.right - (1.9 - i * 0.8) * m, v.top + 15 * m), const Color(0x55101E28), 0.5 * m);
    }
    s
      ..strang(Path()..moveTo(v.right - 3.4 * m, v.top + 14.6 * m)..quadraticBezierTo(v.right - 0.6 * m, v.top + 16.4 * m, v.right + 1.6 * m, v.top + 14.8 * m), _messing, 0.7 * m, h: 0.3 * m)
      ..metall(Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTRB(v.left - 1.5 * m, v.top - 0.4 * m, v.right + 2.4 * m, v.top + 0.8 * m), Radius.circular(0.6 * m))), _messing, h: 0.4 * m);
    _ofen(c, s, p);
    // Der Haken an der Ofentür, auf dem er hängt.
    final h = p.hut, a = Offset(p.ofen.right - 1 * m, h.dy + p.r + 3.5 * m);
    s
      ..strang(Path()..moveTo(a.dx, a.dy)..lineTo(h.dx - 3 * m, a.dy)..quadraticBezierTo(h.dx, a.dy, h.dx, a.dy - 4 * m)..lineTo(h.dx, h.dy), _messing, 1.3 * m, h: 0.6 * m)
      ..metall(eckPfad(a + Offset(0.6 * m, 0), 1.6 * m, 3.8 * m, 0.5 * m), _messing, h: 0.3 * m);
    // Ein Bord, darauf vier Köpfe.
    s.koerper(eckPfad(p.bord.center, p.bord.width, p.bord.height, 0.5 * m), const Color(0xFF8A5A36), h: 1.2 * m, glanz: 0.3);
    for (var i = 0; i < 4; i++) {
      c
        ..save()
        ..translate(p.kopf(i).dx, p.kopf(i).dy)
        ..scale(m);
      _koepfe[i](Stift(c, 60 + i));
      c.restore();
    }
    c.drawRect(alles, Paint()..shader = const RadialGradient(radius: 1.05, colors: [Color(0x00000000), Color(0x99100804)], stops: [0.45, 1]).createShader(alles));
  }

  static void _ofen(Canvas c, Stift s, Ofenplan p) {
    final m = p.m, o = p.ofen, mitte = p.glut.dy;
    // Rohr, Haube, Bauch.
    s
      ..koerper(Path()..addRect(Rect.fromLTRB(o.right - 15 * m, -4, o.right - 7 * m, o.top + 2 * m)), _eisen, h: 1 * m, glanz: 0.2)
      ..metall(Path()..addRect(Rect.fromLTRB(o.right - 15.8 * m, o.top - 6 * m, o.right - 6.2 * m, o.top - 4.4 * m)), _messing, h: 0.3 * m)
      ..koerper(Path()..moveTo(o.left, o.top + 3 * m)..quadraticBezierTo(o.right - 11 * m, o.top - 3 * m, o.right - 0.5 * m, o.top + 3 * m)..close(), ton(_eisen, 0.06), h: 0.8 * m)
      ..koerper(Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTRB(o.left, o.top + 2.6 * m, o.right, o.bottom), Radius.circular(2 * m))), _eisen, h: 1.6 * m, glanz: 0.16, tief: 0.4);
    for (final y in [o.top + 4.4 * m, mitte + 20 * m]) {
      s.metall(Path()..addRect(Rect.fromLTRB(o.left, y, o.right + 0.7 * m, y + 1.5 * m)), _messing, h: 0.3 * m);
    }
    // Gegossene Ranken.
    for (final y in [mitte - 15.5 * m, mitte + 26 * m]) {
      for (var i = 0; i < 4; i++) {
        final q = Offset(o.right - (3.4 + 5.6 * i) * m, y);
        s
          ..linie(Path()..addArc(Rect.fromCircle(center: q, radius: 1.9 * m), i.isEven ? 0 : math.pi, 4.4), ton(_eisen, 0.24), 0.5 * m)
          ..kreis(q, 0.5 * m, ton(_eisen, 0.3));
      }
    }
    // Das Feuerloch, zur Seite offen.
    final loch = Rect.fromCenter(center: Offset(o.right - 3.6 * m, mitte), width: 8.4 * m, height: 25 * m);
    s
      ..koerper(Path()..addRRect(RRect.fromRectAndRadius(loch.inflate(1.4 * m), Radius.circular(5 * m))), ton(_eisen, 0.12), h: 0.5 * m)
      ..koerper(Path()..addRRect(RRect.fromRectAndRadius(loch, Radius.circular(4 * m))), const Color(0xFF1A0C06), h: 0);
    // Das Blech davor, falls ein Funke springt.
    s.metall(vieleck([Offset(o.right - 7 * m, loch.bottom + 1 * m), Offset(o.right + 1 * m, loch.bottom + 1 * m), Offset(o.right + 5 * m, loch.bottom + 3 * m), Offset(o.right - 6 * m, loch.bottom + 3 * m)]), const Color(0xFF8C6A34), h: 0.5 * m);
  }

  static Path _loch(Ofenplan p) => Path()..addRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(p.ofen.right - 3.6 * p.m, p.glut.dy), width: 8.4 * p.m, height: 25 * p.m), Radius.circular(4 * p.m)));

  /// Glut, Flammen und der warme Schein auf allem, was in der Nähe ist.
  static void feuer(Canvas c, Ofenplan p, double t, double glut) {
    final m = p.m, loch = _loch(p), b = loch.getBounds(), s = Stift(c, 9);
    c
      ..save()
      ..clipPath(loch)
      ..drawRect(b, Paint()..shader = LinearGradient(begin: Alignment.bottomCenter, end: Alignment.topCenter, colors: [const Color(0xFFFFC65A), const Color(0xFFE8712A), Color.lerp(const Color(0xFF5A1E0C), const Color(0xFFB5491C), (glut - 0.8).clamp(0, 1))!, const Color(0xFF1D0C06)], stops: const [0, 0.25, 0.6, 1]).createShader(b));
    for (var i = 0; i < 6; i++) {
      final x = b.left + b.width * (i + 0.5) / 6, h = (7 + 5 * math.sin(t * (3.1 + i * 0.7) + i * 1.9)) * glut * m, y = b.bottom - 3 * m;
      c.drawPath(
        Path()..moveTo(x - 1.7 * m, y)..quadraticBezierTo(x - 1.2 * m, y - h * 0.5, x + math.sin(t * 4 + i) * 0.8 * m, y - h)..quadraticBezierTo(x + 1.4 * m, y - h * 0.4, x + 1.7 * m, y)..close(),
        Paint()..blendMode = BlendMode.plus..color = i.isEven ? const Color(0x99FFB347) : const Color(0x80FF8A2B),
      );
    }
    for (var i = 0; i < 7; i++) {
      final q = Offset(b.left + b.width * ((i * 0.37 + 0.1) % 1), b.bottom - (1.6 + (i % 3) * 1.1) * m);
      s.kreis(q, (1.1 + 0.3 * (i % 2)) * m, Color.lerp(const Color(0xFF7A2A10), const Color(0xFFFFB04A), 0.5 + 0.4 * math.sin(t * 1.7 + i * 2.1))!);
    }
    c.restore();
    for (var i = 1; i < 4; i++) {
      final x = b.left + b.width * i / 4;
      s.strich(Offset(x, b.top + 0.6 * m), Offset(x, b.bottom - 0.6 * m), const Color(0xE6191516), 0.7 * m);
    }
    c.drawCircle(p.glut, 40 * m, Paint()..blendMode = BlendMode.plus..shader = RadialGradient(colors: [Color.fromRGBO(255, 138, 50, (0.34 * glut).clamp(0, 0.7)), const Color(0x00FF7A28)]).createShader(Rect.fromCircle(center: p.glut, radius: 40 * m)));
  }

  /// Draußen zieht die Nacht vorbei.
  static void draussen(Canvas c, Ofenplan p, double t) {
    final v = p.fenster.deflate(2 * p.m), m = p.m, s = Stift(c, 3);
    c
      ..save()
      ..clipRect(v)
      ..drawRect(v, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF0F1A2E), Color(0xFF26395A), Color(0xFF6E86A8)]).createShader(v));
    for (final (tempo, hoch, farbe) in const [(3.0, 0.52, Color(0xFF2A3D5C)), (9.0, 0.74, Color(0xFF8FA6C2))]) {
      final berg = Path()..moveTo(v.left, v.bottom + 1);
      for (var i = 0; i <= 24; i++) {
        final x = v.width * i / 24, u = (x / m + t * tempo) * 0.16;
        berg.lineTo(v.left + x, v.top + v.height * (hoch + 0.1 * math.sin(u) + 0.06 * math.sin(u * 2.3 + 1)));
      }
      c.drawPath(berg..lineTo(v.right, v.bottom + 1)..close(), Paint()..color = farbe);
    }
    final z = MaterialZufall(8);
    for (var i = 0; i < 34; i++) {
      final tief = z.zwischen(0.4, 1), x = (z.naechste() - t * z.zwischen(0.5, 0.75) * tief) % 1, y = (z.naechste() + t * z.zwischen(0.1, 0.22) * tief) % 1;
      s.kreis(Offset(v.left + v.width * x, v.top + v.height * y), 0.34 * m * tief + 0.1 * m, Color.fromRGBO(240, 246, 255, 0.35 + 0.5 * tief));
    }
    c.restore();
  }

  // ---------------------------------------------------------------- Wem er passt

  /// Wo auf dem Kopf [i] der Hut sitzt und wie groß er dort ist, in Teilen von [Ofenplan.m].
  static const sitz = [(-7.1, 2.65), (-5.8, 2.2), (-5.85, 1.8), (-4.35, 1.2)];

  static final _koepfe = <void Function(Stift)>[
    // Eine Dame aus Holz, wie sie im Hutladen steht.
    (s) {
      s
        ..koerper(ovalPfad(const Offset(0, -0.3), 4.6, 1.2), const Color(0xFF6B4426), h: 0.3)
        ..koerper(Path()..moveTo(-1.7, -0.5)..quadraticBezierTo(-0.7, -1.6, -0.8, -3)..lineTo(0.8, -3)..quadraticBezierTo(0.7, -1.6, 1.7, -0.5)..close(), const Color(0xFFD9A878), h: 0.2)
        ..koerper(ovalPfad(const Offset(0, -5), 3.9, 4.9), const Color(0xFFE2B384), h: 0.3, glanz: 0.3)
        ..koerper(Path()..moveTo(-2.3, -4)..quadraticBezierTo(-2.6, -8, 0, -7.9)..quadraticBezierTo(2.6, -8, 2.3, -4)..quadraticBezierTo(1.7, -5.8, 0.9, -6.3)..quadraticBezierTo(-1.2, -6.1, -2.3, -4), const Color(0xFF2A1B14), h: 0.1);
      for (final x in const [-0.9, 0.9]) {
        s.linie(Path()..moveTo(x - 0.4, -5)..quadraticBezierTo(x, -4.7, x + 0.4, -5), const Color(0xFF4A2D1B), 0.2);
      }
      s.linie(Path()..moveTo(-0.5, -3.5)..quadraticBezierTo(0, -3.2, 0.5, -3.5), const Color(0xFFB4574A), 0.34);
    },
    // Eine Puppe, so groß wie ein Kind sein müsste, wenn es ein sehr kleines Kind wäre.
    (s) {
      s
        ..koerper(Path()..moveTo(-1.9, 0)..quadraticBezierTo(-1.4, -2, 0, -2.2)..quadraticBezierTo(1.4, -2, 1.9, 0)..close(), const Color(0xFF6F8FB3), h: 0.2)
        ..koerper(kreisPfad(const Offset(0, -3.8), 1.95), const Color(0xFFF0C6A4), h: 0.2, glanz: 0.3)
        ..koerper(Path()..moveTo(-1.95, -3.7)..quadraticBezierTo(-1.9, -6, 0, -5.9)..quadraticBezierTo(1.9, -6, 1.95, -3.7)..quadraticBezierTo(0, -5.4, -1.95, -3.7), const Color(0xFFB9752F), h: 0.1);
      for (final x in const [-1.0, 1.0]) {
        s
          ..koerper(ovalPfad(Offset(x * 2.3, -2.9), 0.8, 1.9), const Color(0xFFB9752F), h: 0.1)
          ..kreis(Offset(x * 0.7, -3.7), 0.22, const Color(0xFF2B2521))
          ..hauch(Offset(x * 1.1, -3.1), 0.6, const Color(0x99E07C66));
      }
      s.linie(Path()..moveTo(-0.4, -2.9)..quadraticBezierTo(0, -2.6, 0.4, -2.9), const Color(0xFFA04A3E), 0.2);
    },
    // Eine Katze aus Porzellan.
    (s) {
      const f = Color(0xFFE9E4DA);
      s
        ..koerper(Path()..moveTo(-1.9, 0)..cubicTo(-2.2, -2, -1, -3, 0, -3)..cubicTo(1, -3, 2.2, -2, 1.9, 0)..close(), f, h: 0.2)
        ..koerper(vieleck(const [Offset(-1.6, -4.2), Offset(-1.7, -6), Offset(-0.4, -5.2)]), f, h: 0.1)
        ..koerper(vieleck(const [Offset(1.6, -4.2), Offset(1.7, -6), Offset(0.4, -5.2)]), f, h: 0.1)
        ..koerper(ovalPfad(const Offset(0, -3.8), 3.5, 3), f, h: 0.2, glanz: 0.35)
        ..linie(Path()..moveTo(1.7, -0.3)..cubicTo(3.2, -0.6, 3, -2.2, 2.4, -2.6), f, 0.6);
      for (final x in const [-1.0, 1.0]) {
        s
          ..koerper(ovalPfad(Offset(x * 0.75, -3.9), 0.66, 0.8), const Color(0xFF7FA05A), h: 0, kante: 0.05)
          ..strich(Offset(x * 0.75, -4.15), Offset(x * 0.75, -3.65), const Color(0xFF1D1A17), 0.2)
          ..strich(Offset(x * 0.8, -3), Offset(x * 2.3, -3.2), const Color(0x88605A50), 0.1)
          ..strich(Offset(x * 0.8, -2.8), Offset(x * 2.2, -2.6), const Color(0x88605A50), 0.1);
      }
      s.koerper(vieleck(const [Offset(-0.25, -3.2), Offset(0.25, -3.2), Offset(0, -2.9)]), const Color(0xFFD98F88), h: 0, kante: 0);
    },
    // Ein Ei.
    (s) => s
      ..koerper(ovalPfad(const Offset(0, -0.25), 2.5, 0.8), const Color(0xFF7FA3B8), h: 0.2)
      ..koerper(Path()..moveTo(-0.4, -0.4)..lineTo(0.4, -0.4)..lineTo(0.4, -1.2)..lineTo(-0.4, -1.2)..close(), const Color(0xFF7FA3B8), h: 0.1)
      ..koerper(Path()..moveTo(-1.25, -2.1)..quadraticBezierTo(-1, -1, 0, -1)..quadraticBezierTo(1, -1, 1.25, -2.1)..close(), const Color(0xFF8FB4C9), h: 0.2, glanz: 0.35)
      ..koerper(Path()..moveTo(-1.05, -2.2)..cubicTo(-1.05, -3.6, -0.5, -4.4, 0, -4.4)..cubicTo(0.5, -4.4, 1.05, -3.6, 1.05, -2.2)..quadraticBezierTo(0, -1.9, -1.05, -2.2), const Color(0xFFF1E0C6), h: 0.1, glanz: 0.35),
  ];
}
