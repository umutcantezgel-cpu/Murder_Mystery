import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../scherenmotive.dart';
import '../scherenschnitt_spiel.dart';
import 'geraet.dart';
import 'stift.dart';

/// Ein Tisch mit einem alten Foto, danach ein Bogen schwarzes Papier, am Ende eine Wand mit einem Schatten.
class Scherenplan {
  Scherenplan(Rect frei, this.g, this.leute, {required int loch}) {
    hoch = frei.height > frei.width * 0.9;
    final b = g.width, h = g.height;
    if (hoch) {
      k = math.min(b / 57, h / 123.5);
      foto = Rect.fromCenter(center: Offset(b / 2, frei.top + 27 * k), width: 53.4 * k, height: 40 * k);
      m = math.min(47 * k / 100, (h * 0.76 - frei.top - 3 * k) / 131);
      ecke = Offset(b / 2 - 50 * m, frei.top + 3 * k);
      schatten = Offset(b / 2, frei.top + 36 * k);
      rueck = Rect.fromCenter(center: Offset(b / 2, foto.bottom + 13.5 * k), width: 47 * k, height: 20 * k);
    } else {
      k = math.min(b / 123.5, h / 57);
      foto = Rect.fromCenter(center: Offset(b / 2 + 11 * k, h / 2 + 0.4 * k), width: 66 * k, height: 47 * k);
      m = 49 * k / 131;
      ecke = Offset(b / 2 + 14 * k - 50 * m, h / 2 - 62.5 * m);
      schatten = Offset(b / 2 + 13 * k, h * 0.42);
      rueck = Rect.fromLTWH(b / 2 - 58.6 * k, h / 2 - 16 * k, 33 * k, 22 * k);
    }
    for (var i = 0; i < leute; i++) {
      sitz.add(Offset(foto.left + foto.width * (0.045 + 0.91 * (i + 0.5) / math.max(1, leute)), foto.top + foto.height * 0.5));
    }
    breit = leute == 0 ? 8 * k : foto.width * 0.91 / leute;
  }

  final Size g;
  final int leute;
  late final bool hoch;

  /// Einheiten der Szene je gezeichneter Einheit, und je Einheit des Motivs auf dem Bogen.
  late final double k, m;
  late final Rect foto;

  /// Dasselbe Foto von hinten, mit den Namen in blauer Tinte.
  late final Rect rueck;

  /// Wo auf dem Bogen das Feld des Motivs anfängt, und wo am Ende der Schatten steht.
  late final Offset ecke, schatten;

  /// Wo auf dem Foto jemand sitzt, von links, und wie breit so ein Platz ist.
  final sitz = <Offset>[];
  late final double breit;

  Offset zu(Offset p) => ecke + p * m;
  Offset von(Offset p) => (p - ecke) / m;
  Rect get bogen => Rect.fromLTWH(ecke.dx - 4 * m, ecke.dy - 3 * m, 108 * m, 131 * m);

  static double teil(Size g) => 0.3;
}

abstract final class Scherenmaler {
  static const schwarz = Color(0xFF1D1A22), golden = Color(0xFFFFD98A), _kreide = Color(0xFFE9E4DA), _tinte = Color(0xFF2F4A7A);

  static void tisch(Canvas c, Scherenplan p) {
    final s = Stift(c, 3301), k = p.k;
    maleHolz(s, Path()..addRect((Offset.zero & p.g).inflate(3)), const Color(0xFF7A5638), h: 0);
    // Der Zeichenblock, grau, und ein Bleistift, der viel zu kurz ist.
    final b = p.hoch ? Rect.fromLTRB(1.2 * k, p.foto.top - 4 * k, p.g.width - 1.2 * k, p.g.height * 0.775) : Rect.fromLTRB(p.foto.left - 5 * k, 2 * k, p.foto.right + 3.4 * k, p.g.height - 2 * k);
    s
      ..koerper(Path()..addRect(b.shift(Offset(0.7 * k, 0.9 * k))), const Color(0xFF26232B), h: 1 * k)
      ..koerper(Path()..addRect(b), const Color(0xFFA9A69E), h: 0.3 * k, glanz: 0.12, tief: 0.1);
    for (var x = b.left + 2 * k; x < b.right - 1 * k; x += 2.2 * k) {
      s
        ..kreis(Offset(x, b.top + 0.9 * k), 0.42 * k, const Color(0xFF3A2A1E))
        ..linie(Path()..addArc(Rect.fromCenter(center: Offset(x, b.top + 0.1 * k), width: 0.9 * k, height: 2 * k), 0.6, -4.4), const Color(0xFFC9CCD2), 0.24 * k);
    }
    c.drawRect(Offset.zero & p.g, Paint()..shader = ui.Gradient.radial(b.center - Offset(0, b.height * 0.2), p.g.longestSide * 0.72, const [Color(0x22FFE6B0), Color(0xB00A0608)], const [0.2, 1]));
  }

  // ------------------------------------------------------------- Das Foto

  /// Silvester neunzehnhundertsechzig: eine Reihe Schreibmaschinen, dahinter Frauen, darüber Luftschlangen. Dort, wo jemand fehlt, ist ein Loch.
  static void foto(Canvas c, Scherenplan p, List<ui.Image?> leute, Scherenmotiv motiv, int loch) {
    final r = Offset.zero & p.foto.size, s = Stift(c, 3302), k = p.k;
    c.saveLayer(r.inflate(4), Paint()..colorFilter = const ColorFilter.matrix([0.42, 0.5, 0.12, 0, 12, 0.36, 0.45, 0.11, 0, 6, 0.27, 0.35, 0.1, 0, 0, 0, 0, 0, 1, 0]));
    s.koerper(Path()..addRRect(RRect.fromRectAndRadius(r, Radius.circular(0.4 * k))), const Color(0xFFF8F6F0), h: 0.7 * k, tief: 0.06);
    final bild = r.deflate(1.7 * k), pult = bild.top + bild.height * 0.63;
    c
      ..save()
      ..clipRect(bild)
      ..drawRect(bild, Paint()..shader = ui.Gradient.linear(bild.topCenter, bild.bottomCenter, const [Color(0xFF6E6A74), Color(0xFFA8A4A8)]));
    // Fenster mit Nacht dahinter, das größte am Platz mit dem Loch.
    for (final (x, w) in [(loch < 0 ? 0.68 : (loch + 0.5) / p.leute, 0.2), (0.17, 0.13)]) {
      final f = Rect.fromCenter(center: Offset(bild.left + bild.width * x, bild.top + bild.height * 0.27), width: bild.width * w, height: bild.height * 0.42);
      s
        ..koerper(Path()..addRect(f.inflate(0.7 * k)), const Color(0xFFDAD6D0), h: 0.4 * k)
        ..koerper(Path()..addRect(f), const Color(0xFF20222E), h: 0);
      // Draußen steigt schon die erste Rakete.
      for (var i = 0; i < 14; i++) {
        final w2 = i / 14 * 2 * math.pi, m = f.center - Offset(f.width * 0.1, f.height * 0.12);
        s.strich(m + Offset.fromDirection(w2, 0.6 * k), m + Offset.fromDirection(w2, 2.2 * k), const Color(0xCCFFF4D8), 0.18 * k);
      }
      s
        ..strich(f.topCenter, f.bottomCenter, const Color(0xFFDAD6D0), 0.5 * k)
        ..strich(f.centerLeft, f.centerRight, const Color(0xFFDAD6D0), 0.5 * k);
    }
    // Luftschlangen.
    for (var i = 0; i < 9; i++) {
      final a = Offset(bild.left + bild.width * (0.04 + i * 0.115), bild.top - 0.5 * k), l = s.z.zwischen(0.16, 0.34) * bild.height, w = Path()..moveTo(a.dx, a.dy);
      for (var y = 0.0; y < l; y += 0.3 * k) {
        w.lineTo(a.dx + 0.9 * k * math.sin(y / k * 1.6 + i), a.dy + y);
      }
      s.linie(w, [const Color(0xFFF2F0EA), const Color(0xFF4A4650), const Color(0xFFC8C4BC)][i % 3], 0.36 * k);
    }
    // Die Leute und davor das lange Pult mit den Maschinen.
    for (final (i, b) in leute.indexed) {
      if (b == null) continue;
      final o = p.sitz[i] - p.foto.topLeft, q = p.breit * 1.5, y = pult + 0.6 * k - q * 0.95 + (i.isEven ? 0 : 0.8 * k);
      c.drawImageRect(b, Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble()), Rect.fromLTWH(o.dx - q / 2, y, q, q), Paint()..filterQuality = FilterQuality.medium);
    }
    s.koerper(Path()..addRect(Rect.fromLTRB(bild.left - 1, pult, bild.right + 1, bild.bottom + 1)), const Color(0xFF6A625E), h: 0.5 * k);
    c.drawRect(Rect.fromLTRB(bild.left, pult, bild.right, pult + 0.5 * k), Paint()..color = const Color(0x88FFFFFF));
    for (var i = 0; i < p.leute; i++) {
      final o = Offset(p.sitz[i].dx - p.foto.left, pult + 2.2 * k), b = p.breit * 0.4;
      s
        ..koerper(eckPfad(o - Offset(0, 2.1 * k), b * 1.1, 2.4 * k, 0.1 * k), const Color(0xFFF2F0EA), h: 0.2 * k)
        ..koerper(eckPfad(o - Offset(0, 0.7 * k), b * 2, 1.2 * k, 0.5 * k), const Color(0xFF2E2C34), h: 0.4 * k)
        ..koerper(vieleck([o + Offset(-b * 0.9, -0.4 * k), o + Offset(b * 0.9, -0.4 * k), o + Offset(b * 1.1, 2.6 * k), o + Offset(-b * 1.1, 2.6 * k)]), const Color(0xFF4A4852), h: 0.5 * k);
      for (var j = 0; j < 3; j++) {
        for (var x = -3; x <= 3; x++) {
          s.kreis(o + Offset(x * b * 0.26, (0.4 + j * 0.75) * k), 0.24 * k, const Color(0xFFE6E4DE));
        }
      }
      maleText(c, '${i + 1}', o + Offset(0, 4.6 * k), 1.7 * k, const Color(0xFFEDEAE2));
    }
    c.restore();
    // Ein Knick, zwei Flecken und heller Staub.
    s
      ..strich(Offset(bild.left + bild.width * 0.36, r.top), Offset(bild.left + bild.width * 0.33, r.bottom), const Color(0x55FFFFFF), 0.2 * k)
      ..hauch(bild.topRight + Offset(-3 * k, 4 * k), 4 * k, const Color(0x33C8B890))
      ..hauch(bild.bottomLeft + Offset(5 * k, -3 * k), 5 * k, const Color(0x33C8B890));
    c.restore();
    if (loch < 0) return;
    // Das Loch: Darunter liegt der graue Block.
    final o = p.sitz[loch] - p.foto.topLeft, q = p.breit * 1.3 / 100, w = motiv.pfad.transform((Matrix4.identity()
      ..translateByDouble(o.dx - 46 * q, pult + 0.4 * k - 122 * q, 0, 1)
      ..scaleByDouble(q, q, 1, 1)).storage);
    c
      ..drawPath(w, Paint()..color = const Color(0xFF9B988F))
      ..save()
      ..clipPath(w)
      ..drawPath(w, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1 * k
        ..color = const Color(0x77000000)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 0.4 * k))
      ..restore()
      ..drawPath(w, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.16 * k
        ..color = const Color(0xCCFFFDF6));
  }

  /// Ein kleiner Zettel mit einem Namen, der sich auf das Foto legt.
  static void namenszettel(Canvas c, Offset o, String name, double auf, double k, double breit, int i) {
    if (auf < 0.02) return;
    final s = Stift(c, 3310 + i), h = 3 * k, b = math.max(breit * 0.98, 3 * k), q = Curves.easeOutBack.transform(auf.clamp(0.0, 1.0));
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate((i.isEven ? 0.05 : -0.06))
      ..scale(q);
    s.koerper(eckPfad(Offset.zero, b, h, 0.2 * k), name.isEmpty ? const Color(0xFFFFE9B0) : const Color(0xFFF8F3E4), h: 0.5 * k);
    maleText(c, name.isEmpty ? '?' : name, Offset.zero, math.min(1.9 * k, b / (math.max(3, name.length) * 0.54)), _tinte);
    c.restore();
  }

  /// Die Rückseite: Namen in blauer Tinte, und das Loch geht auch durch die Schrift. Der nächste Name ist unterstrichen.
  static void rueckseite(Canvas c, Scherenplan p, List<String> namen, int gezaehlt, Scherenmotiv motiv) {
    final s = Stift(c, 3319), r = p.rueck, k = p.k, loch = namen.indexOf('');
    c
      ..save()
      ..translate(r.center.dx, r.center.dy)
      ..rotate(-0.02);
    final v = Rect.fromCenter(center: Offset.zero, width: r.width, height: r.height);
    s.koerper(Path()..addRRect(RRect.fromRectAndRadius(v, Radius.circular(0.4 * k))), const Color(0xFFF1E6CC), h: 0.8 * k, tief: 0.1);
    s.hauch(v.topRight + Offset(-5 * k, 5 * k), 5 * k, const Color(0x22A07A40));
    // Drei Zeilen, das Loch steht dort, wo ein Name stand.
    final zeilen = <List<int>>[], je = (namen.length / 3).ceil();
    for (var i = 0; i < namen.length; i += je) {
      zeilen.add([for (var j = i; j < math.min(namen.length, i + je); j++) j]);
    }
    for (final (z, zeile) in zeilen.indexed) {
      final y = v.top + v.height * (z + 0.72) / (zeilen.length + 0.44);
      for (final (j, i) in zeile.indexed) {
        final o = Offset(v.left + v.width * (j + 0.5) / je, y);
        if (i == loch) {
          final q = v.height * 0.36 / 125, w = motiv.pfad.transform((Matrix4.identity()
            ..translateByDouble(o.dx + 48 * q, o.dy - 60 * q, 0, 1)
            ..scaleByDouble(-q, q, 1, 1)).storage);
          c
            ..drawPath(w, Paint()..color = const Color(0xFF8D8A82))
            ..drawPath(w, Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 0.2 * k
              ..color = const Color(0x88503A20));
          continue;
        }
        final da = i < gezaehlt;
        maleText(c, i == namen.length - 1 ? namen[i] : '${namen[i]},', o, math.min(2.9 * k, v.width / je * 0.92 / ((namen[i].length + 1) * 0.5)), da ? _tinte.withValues(alpha: 0.4) : _tinte);
        if (i == gezaehlt || gezaehlt == loch && i == loch + 1) s.strich(o + Offset(-namen[i].length * 0.75 * k, 2 * k), o + Offset(namen[i].length * 0.7 * k, 1.8 * k), _tinte, 0.26 * k);
      }
    }
    c.restore();
  }

  // ------------------------------------------------------------- Der Bogen

  static void bogen(Canvas c, Scherenplan p, ScherenSpiel spiel) {
    final s = Stift(c, 3320), r = p.bogen;
    s.koerper(Path()..addRect(r), schwarz, h: 1 * p.k, glanz: 0.06, tief: 0.3);
    for (var i = 0; i < 260; i++) {
      final o = Offset(s.z.zwischen(r.left, r.right), s.z.zwischen(r.top, r.bottom)), w = s.z.zwischen(0, 3.2);
      s.strich(o, o + Offset.fromDirection(w, s.z.zwischen(0.4, 1.6) * p.k), const Color(0x0EFFFFFF), 0.12 * p.k);
    }
    // Die Linie, mit weißem Stift durchgepaust. In schweren Aufgaben fehlen Stücke davon.
    final n = spiel.umriss.length, luecken = spiel.szene['luecken'] is num ? (spiel.szene['luecken']! as num).round() : 0;
    final stift = Paint()
      ..strokeWidth = 0.34 * p.k
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < n; i++) {
      if (luecken > 0) {
        final a = (i / n * luecken + 0.62) % 1.0;
        if (a < 0.42) continue;
      }
      if (i % 5 == 4) continue;
      c.drawLine(p.zu(spiel.umriss[i]), p.zu(spiel.umriss[(i + 1) % n]), stift..color = _kreide.withValues(alpha: s.z.zwischen(0.6, 0.95)));
    }
  }

  /// Der eigene Schnitt als geschlossener Umriss, so wie er geworden ist, mit Kerben dort, wo man abgesetzt hat.
  static Path stueck(ScherenSpiel s) {
    final n = s.umriss.length, w = Path();
    for (var i = 0; i <= n; i++) {
      final j = i % n;
      var d = s.abweichung[j];
      for (final a in s.absaetze) {
        final x = (j * ScherenSpiel.je - a).abs();
        if (x < 1.6) d += (1 - x / 1.6) * 2.4;
      }
      final o = s.umriss[j] + s.normale[j] * d;
      i == 0 ? w.moveTo(o.dx, o.dy) : w.lineTo(o.dx, o.dy);
    }
    return w..close();
  }

  /// Der Spalt, den die Schere bisher gelassen hat.
  static void spalt(Canvas c, Scherenplan p, ScherenSpiel s) {
    final bis = math.min(s.umriss.length, (s.weg / ScherenSpiel.je).floor());
    if (bis < 1) return;
    final w = Path();
    for (var i = 0; i <= bis; i++) {
      final j = i % s.umriss.length, o = p.zu(s.umriss[j] + s.normale[j] * s.abweichung[j]);
      i == 0 ? w.moveTo(o.dx, o.dy) : w.lineTo(o.dx, o.dy);
    }
    Paint strich(double b, Color f) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = b
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = f;
    c
      ..drawPath(w.shift(Offset(-0.12 * p.k, -0.16 * p.k)), strich(0.95 * p.k, const Color(0xFF0A080C)))
      ..drawPath(w, strich(0.66 * p.k, const Color(0xFFB9B5AB)));
    for (final a in s.absaetze) {
      final j = (a / ScherenSpiel.je).floor() % s.umriss.length, o = s.umriss[j] + s.normale[j] * s.abweichung[j];
      c.drawLine(p.zu(o), p.zu(o + s.normale[j] * 2.6), strich(0.5 * p.k, const Color(0xFFB9B5AB)));
    }
  }

  /// Eine Schere, deren Spitze in [o] liegt und nach [w] zeigt. [auf] von null bis eins.
  static void schere(Canvas c, Offset o, double w, double auf, double k) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(w)
      ..scale(k * 1.5);
    final s = Stift(c, 3330);
    c.translate(-6.4, 0);
    for (final v in const [-1.0, 1.0]) {
      c
        ..save()
        ..rotate((0.05 + 0.22 * auf) * v);
      s
        ..metall(Path()
          ..moveTo(-0.8, -0.55 * v)
          ..lineTo(6.6, 0)
          ..lineTo(-0.8, 0.45 * v)
          ..close(), const Color(0xFFC6CAD2), h: 0.35)
        ..koerper(
          Path()
            ..fillType = PathFillType.evenOdd
            ..addOval(Rect.fromCenter(center: Offset(-4.6, 1.3 * v), width: 4, height: 2.8))
            ..addOval(Rect.fromCenter(center: Offset(-4.6, 1.3 * v), width: 2.6, height: 1.5)),
          const Color(0xFF3F7A76),
          h: 0.4,
          glanz: 0.4,
        )
        ..metall(vieleck([Offset(-2.8, 0.8 * v), Offset(-0.6, 0.4 * v), Offset(-0.6, -0.45 * v), Offset(-3.1, 0.1 * v)]), const Color(0xFFC6CAD2), h: 0.2);
      c.restore();
    }
    s.metall(kreisPfad(Offset.zero, 0.5), const Color(0xFFC79A3F), h: 0.1);
    c.restore();
  }

  // ------------------------------------------------------------- Die Wand

  static void wand(Canvas c, Scherenplan p) {
    final g = p.g, k = p.k, s = Stift(c, 3340), tisch = g.height * (p.hoch ? 0.8 : 0.86);
    c.drawRect(Offset.zero & g, Paint()..color = const Color(0xFFB98F5E));
    for (var x = 0.0; x < g.width; x += 4.4 * k) {
      c.drawRect(Rect.fromLTWH(x, 0, 2.2 * k, tisch), Paint()..color = const Color(0x12402410));
    }
    c.drawRect(Offset.zero & g, Paint()..shader = ui.Gradient.radial(p.schatten, (p.hoch ? 52 : 44) * k, const [Color(0x66FFE9B0), Color(0x00FFE0A0), Color(0xD9140A0A)], const [0, 0.5, 1]));
    maleHolz(s, Path()..addRect(Rect.fromLTRB(-3, tisch, g.width + 3, g.height + 3)), const Color(0xFF5A3A28), h: 1);
  }

  /// Der Schatten des ausgeschnittenen Stücks, groß und ein wenig unscharf, und unten das Stück selbst an einem Stab vor der Lampe.
  static void schatten(Canvas c, Scherenplan p, Path stueck, ScherenSpiel spiel, double seit, double t) {
    final auf = Curves.easeOutCubic.transform((seit / 1.3).clamp(0.0, 1.0)), k = p.k, wiegt = 0.02 * math.sin(t * 1.3), r = stueck.getBounds(), q = p.hoch ? math.min(0.6 * k, (p.g.width / 2 - 2.5 * k) / math.max(50 - r.left, r.right - 50)) : 0.38 * k, klein = q * 0.3;
    final fuss = Offset(p.schatten.dx, p.g.height * (p.hoch ? 0.8 : 0.86) + 1 * k), oben = fuss - Offset(0, (p.hoch ? 15 : 9) * k);
    void motiv(Offset o, double m, double w, void Function() male) {
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..rotate(w)
        ..scale(m)
        ..translate(-50, -62.5);
      male();
      c.restore();
    }

    // Der große Schatten wächst aus dem kleinen Stück heraus.
    motiv(Offset.lerp(oben, p.schatten, auf)!, klein + (q - klein) * auf, wiegt, () {
      final farbe = Color.fromRGBO(44, 24, 20, 0.86 * auf);
      c.saveLayer(const Rect.fromLTWH(-20, -20, 140, 165), Paint()..imageFilter = ui.ImageFilter.blur(sigmaX: 0.5 * k * p.m, sigmaY: 0.5 * k * p.m, tileMode: TileMode.decal));
      c.drawPath(stueck, Paint()..color = farbe);
      for (final l in spiel.motiv.luft) {
        c.drawPath(l.pfad, Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = l.breit * 1.2
          ..blendMode = BlendMode.clear);
      }
      c.restore();
    });
    // Wo man abgesetzt hat, sieht man es.
    if (seit > 1.4) {
      final a = ((seit - 1.4) / 0.6).clamp(0.0, 1.0);
      motiv(p.schatten, q, wiegt, () {
        for (final x in spiel.absaetze) {
          final j = (x / ScherenSpiel.je).floor() % spiel.umriss.length;
          c.drawCircle(spiel.umriss[j] + spiel.normale[j] * 1.5, 4.4 * a, Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.8
            ..color = golden.withValues(alpha: 0.9 * a));
        }
      });
    }
    // Lampe, Stab und Stück.
    final s = Stift(c, 3350);
    c.drawCircle(fuss - Offset(0, 4 * k), 11 * k, Paint()
      ..blendMode = BlendMode.plus
      ..shader = ui.Gradient.radial(fuss - Offset(0, 4 * k), 11 * k, const [Color(0x88FFE0A0), Color(0x00FFE0A0)]));
    s
      ..strich(fuss, oben + Offset(0, 14 * klein / 0.3 * 0.3), const Color(0xFFD9C08A), 0.6 * k)
      ..koerper(eckPfad(fuss, 5 * k, 1.8 * k, 0.8 * k), const Color(0xFF7A5232), h: 0.5 * k);
    motiv(oben, klein, -wiegt * 1.4, () {
      c.drawPath(stueck, Paint()..color = schwarz);
      for (final l in spiel.motiv.luft) {
        c.drawPath(l.pfad, Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = l.breit * 1.2
          ..color = const Color(0xFFE8C888));
      }
      c.drawPath(stueck, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = const Color(0x99FFE6B0));
    });
  }
}
