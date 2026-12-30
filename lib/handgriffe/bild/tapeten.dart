import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../tapete_spiel.dart';
import 'stift.dart';

/// Tapeten aus dreißig Jahren, gerissene Ränder und Papier, das sich umlegt. Maße in Einheiten der Szene.
abstract final class Tapeten {
  static const kern = Color(0xFFF3E9D2), rueck = Color(0xFFDCCBA6);

  static const farben = <String, Color>{
    'damast': Color(0xFFA6606A),
    'rosen': Color(0xFFEFE3CB),
    'streifen': Color(0xFFE9C766),
    'punkte': Color(0xFFF2E6CC),
    'schiffe': Color(0xFFA9CFC4),
    'papageien': Color(0xFF5E8A52),
    'sterne': Color(0xFF24407A),
    'kreise': Color(0xFFD98A3A),
    'karo': Color(0xFFCFE0D4),
    'fische': Color(0xFF3F7F94),
    'noten': Color(0xFFE6D3DD),
    'kakteen': Color(0xFFF0D2B0),
  };

  static Paint _z(Color f, double b) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = b
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..color = f;

  static final kernStrich = _z(kern, 0.5);

  static Paint _f(Color f) => Paint()..color = f;

  /// Das Muster über [r]. Ein Rapport ist etwa zehn Einheiten breit, damit man ihn auch am schmalen Rand erkennt.
  static void muster(Canvas c, String art, Rect r, {Color? farbe, int samen = 1}) {
    final g = farbe ?? farben[art] ?? farben['streifen']!, z = MaterialZufall(samen * 7 + art.length);
    c
      ..save()
      ..clipRect(r)
      ..drawRect(r, _f(g));
    void raster(double w, double h, void Function(Offset o, int i, int j) male, {bool versetzt = true}) {
      for (var j = -1; r.top + (j - 0.5) * h < r.bottom; j++) {
        for (var i = -1; r.left + (i - 1) * w < r.right; i++) {
          male(Offset(r.left + (i + (versetzt && j.isOdd ? 0.5 : 0)) * w + w / 2, r.top + j * h + h / 2), i, j);
        }
      }
    }

    switch (art) {
      case 'damast':
        for (var x = r.left, i = 0; x < r.right; x += 4.2, i++) {
          if (i.isEven) c.drawRect(Rect.fromLTWH(x, r.top, 4.2, r.height), _f(ton(g, -0.07)));
        }
        raster(8.4, 9, (o, i, j) {
          for (final w in const [-1.2, -0.75, -0.36, 0.0, 0.36, 0.75, 1.2]) {
            final p = gedreht(ovalPfad(const Offset(0, -2), 1.1, 3.4), w, o + const Offset(0, 1));
            c
              ..drawPath(p, _f(ton(g, 0.1)))
              ..drawPath(p, _z(const Color(0xAAE9C9A2), 0.18));
          }
          c
            ..drawPath(Path()..moveTo(o.dx - 1.6, o.dy + 2.6)..quadraticBezierTo(o.dx, o.dy + 1, o.dx + 1.6, o.dy + 2.6), _z(const Color(0xAAE9C9A2), 0.22))
            ..drawCircle(o + const Offset(0, 1.2), 0.42, _f(const Color(0xFFE2C07E)));
        });
      case 'rosen':
        raster(9, 9, (o, i, j) {
          final rosa = (i + j).isEven ? const Color(0xFFD9788C) : const Color(0xFFE8A6A0);
          for (final w in const [0.5, 2.4, 4.2]) {
            c.drawPath(gedreht(ovalPfad(const Offset(0, -2.7), 1.2, 2.6), w, o), _f(const Color(0xFF7F9E6A)));
          }
          for (var k = 0; k < 6; k++) {
            c.drawCircle(o + Offset.fromDirection(k * math.pi / 3, 1.1), 1.05, _f(ton(rosa, k.isEven ? 0.12 : 0)));
          }
          c
            ..drawCircle(o, 1.25, _f(ton(rosa, -0.1)))
            ..drawPath(Path()..addArc(Rect.fromCircle(center: o, radius: 0.8), 0.4, 3.6), _z(ton(rosa, -0.32), 0.2))
            ..drawPath(Path()..addArc(Rect.fromCircle(center: o, radius: 0.38), 2, 3.4), _z(ton(rosa, -0.32), 0.18));
        });
      case 'streifen':
        for (var x = r.left, i = 0; x < r.right; x += 3, i++) {
          if (i.isEven) c.drawRect(Rect.fromLTWH(x, r.top, 3, r.height), _f(const Color(0xFFF8EBC4)));
          c.drawRect(Rect.fromLTWH(x + (i.isEven ? 1.35 : 2.8), r.top, i.isEven ? 0.3 : 0.2, r.height), _f(i.isEven ? const Color(0xFFD98C4A) : const Color(0x66A8742A)));
        }
      case 'punkte':
        raster(4.6, 4.2, (o, i, j) {
          final q = o + Offset(z.zwischen(-0.9, 0.9), z.zwischen(-0.8, 0.8)), w = z.zwischen(0.55, 1.05);
          c
            ..drawOval(Rect.fromCenter(center: q, width: w * 2, height: w * z.zwischen(1.7, 2.1)), _f(misch(const Color(0xFFC8402E), const Color(0xFFE2806A), z.zwischen(0, 0.5))))
            ..drawCircle(q - Offset(w * 0.3, w * 0.3), w * 0.22, _f(const Color(0x66FFFFFF)));
        });
      case 'schiffe':
        for (var y = r.top + 1.2, k = 0; y < r.bottom + 2; y += 2.4, k++) {
          final p = Path()..moveTo(r.left - 2, y);
          for (var x = r.left - 2 + (k.isOdd ? 1.2 : 0); x < r.right + 2; x += 2.4) {
            p.quadraticBezierTo(x + 1.2, y - 1, x + 2.4, y);
          }
          c.drawPath(p, _z(const Color(0x885E9C96), 0.24));
        }
        raster(11, 9.6, (o, i, j) {
          final segel = (i + j) % 3 == 0 ? const Color(0xFFD8604A) : const Color(0xFFFBF3E0);
          c
            ..drawPath(Path()..moveTo(o.dx - 2.9, o.dy + 1)..quadraticBezierTo(o.dx, o.dy + 3.6, o.dx + 2.9, o.dy + 1)..close(), _f(const Color(0xFF7A4A2C)))
            ..drawLine(o + const Offset(0, 1), o + const Offset(0, -3.4), _z(const Color(0xFF5A3820), 0.26))
            ..drawPath(Path()..moveTo(o.dx + 0.3, o.dy - 3.1)..quadraticBezierTo(o.dx + 3, o.dy - 1.4, o.dx + 2.3, o.dy + 0.5)..lineTo(o.dx + 0.3, o.dy + 0.5)..close(), _f(segel))
            ..drawPath(Path()..moveTo(o.dx - 0.3, o.dy - 2.5)..quadraticBezierTo(o.dx - 2.2, o.dy - 1, o.dx - 1.9, o.dy + 0.5)..lineTo(o.dx - 0.3, o.dy + 0.5)..close(), _f(ton(segel, -0.1)))
            ..drawPath(Path()..moveTo(o.dx, o.dy - 3.4)..lineTo(o.dx - 1.3, o.dy - 3.8)..lineTo(o.dx, o.dy - 4.2)..close(), _f(const Color(0xFFE2B348)));
        });
      case 'papageien':
        raster(10, 10.4, (o, i, j) {
          c.drawPath(Path()..moveTo(o.dx - 5, o.dy + 3.6)..quadraticBezierTo(o.dx, o.dy + 1.6, o.dx + 5, o.dy + 3.6), _z(const Color(0xFF3E5E34), 0.4));
          for (final (x, w) in const [(-4.0, -0.7), (-2.6, 2.6), (3.2, 0.6), (4.4, 2.2)]) {
            c.drawPath(gedreht(ovalPfad(const Offset(0, -1.2), 1.1, 2.6), w, o + Offset(x, 3)), _f(const Color(0xFF86B06A)));
          }
          final rot = (i + j).isEven, f = rot ? const Color(0xFFD5442E) : const Color(0xFF2F78B0), s = rot ? 1.0 : -1.0;
          Offset p(double x, double y) => o + Offset(x * s, y);
          Path weg(List<(double, double)> l) => vieleck([for (final (x, y) in l) p(x, y)]);
          c
            ..drawPath(weg(const [(-0.5, 1), (0.6, 1.4), (-0.6, 5.4), (-1.3, 5.2)]), _f(const Color(0xFFE8B93E)))
            ..drawPath(gedreht(ovalPfad(Offset.zero, 2.7, 4.8), 0.24 * s, p(0, 0)), _f(f))
            ..drawPath(gedreht(ovalPfad(Offset.zero, 1.3, 3.6), 0.4 * s, p(-0.6, 0.5)), _f(rot ? const Color(0xFF2E8A5C) : const Color(0xFFE8B93E)))
            ..drawCircle(p(0.7, -2.3), 1.25, _f(f))
            ..drawPath(Path()..moveTo(p(1.6, -2.9).dx, p(1.6, -2.9).dy)..quadraticBezierTo(p(3, -2.6).dx, p(3, -2.6).dy, p(2, -1.4).dx, p(2, -1.4).dy)..close(), _f(const Color(0xFF332820)))
            ..drawCircle(p(1, -2.5), 0.42, _f(const Color(0xFFFFF7E4)))
            ..drawCircle(p(1.06, -2.48), 0.2, _f(const Color(0xFF1C1512)));
        });
      case 'sterne':
        c.drawRect(r, Paint()..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, [ton(g, 0.06), ton(g, -0.12)]));
        raster(6.6, 6.2, (o, i, j) {
          if ((i * 3 + j * 5) % 11 == 0) {
            c.drawPath(Path()..addOval(Rect.fromCircle(center: o, radius: 1.5))..addOval(Rect.fromCircle(center: o + const Offset(0.75, -0.3), radius: 1.25))..fillType = PathFillType.evenOdd, _f(const Color(0x99E6C46A)));
            return;
          }
          final q = o + Offset(z.zwischen(-0.6, 0.6), z.zwischen(-0.6, 0.6)), k = z.zwischen(0.7, 1.15);
          c.drawPath(vieleck([for (var w = 0; w < 10; w++) q + Offset.fromDirection(-math.pi / 2 + w * math.pi / 5, w.isEven ? k : k * 0.42)]), _f(const Color(0xFFE6C46A)));
          c.drawCircle(q + const Offset(3.2, 3), 0.18, _f(const Color(0xAAF2DFA0)));
        });
      case 'kreise':
        raster(8.4, 8.4, versetzt: false, (o, i, j) {
          for (final (k, f) in const [(4.1, Color(0xFFF2C46A)), (3.1, Color(0xFFB4502C)), (2.1, Color(0xFFF7E3B4)), (1.0, Color(0xFF7A3A22))]) {
            c.drawRRect(RRect.fromRectAndRadius(Rect.fromCircle(center: o, radius: k), Radius.circular(k * 0.72)), _f(f));
          }
        });
      case 'karo':
        for (var x = r.left; x < r.right; x += 4) {
          c.drawRect(Rect.fromLTWH(x, r.top, 2, r.height), _f(const Color(0x665E9E86)));
        }
        for (var y = r.top; y < r.bottom; y += 4) {
          c.drawRect(Rect.fromLTWH(r.left, y, r.width, 2), _f(const Color(0x665E9E86)));
        }
        raster(8, 8, versetzt: false, (o, i, j) {
          if ((i + j).isEven) c.drawCircle(o + const Offset(-1, -1), 0.8, _f(const Color(0xFFD0574A)));
        });
      case 'fische':
        raster(8, 5.4, (o, i, j) {
          final s = j.isEven ? 1.0 : -1.0, f = const [Color(0xFFF2A65A), Color(0xFFF4DC8C), Color(0xFFE67A6A)][(i + j * 2) % 3];
          c
            ..drawPath(vieleck([o + Offset(-1.8 * s, 0), o + Offset(-3.3 * s, -1.2), o + Offset(-3.3 * s, 1.2)]), _f(ton(f, -0.12)))
            ..drawOval(Rect.fromCenter(center: o, width: 4.6, height: 2.5), _f(f))
            ..drawPath(Path()..addArc(Rect.fromCenter(center: o + Offset(0.5 * s, 0), width: 1.2, height: 2), s > 0 ? -1.2 : 1.94, 2.4), _z(ton(f, -0.3), 0.18))
            ..drawCircle(o + Offset(1.4 * s, -0.35), 0.28, _f(const Color(0xFF1D2A30)))
            ..drawCircle(o + Offset(3.2 * s, -1.4), 0.3, _z(const Color(0x99DDF2F4), 0.14));
        });
      case 'noten':
        raster(11, 8, (o, i, j) {
          for (var k = 0; k < 5; k++) {
            c.drawLine(o + Offset(-4, -1.6 + k * 0.8), o + Offset(4, -1.6 + k * 0.8), _z(const Color(0x66794A66), 0.12));
          }
          for (final (x, y) in const [(-2.6, 0.8), (-0.4, 0.0), (1.8, -0.8)]) {
            final q = o + Offset(x, y);
            c
              ..drawPath(gedreht(ovalPfad(Offset.zero, 1.2, 0.86), -0.4, q), _f(const Color(0xFF5E2F4C)))
              ..drawLine(q + const Offset(0.52, -0.1), q + const Offset(0.52, -2.7), _z(const Color(0xFF5E2F4C), 0.18));
          }
        });
      case 'kakteen':
        raster(8.6, 9, (o, i, j) {
          const f = Color(0xFF5B8F5A);
          c
            ..drawPath(vieleck([o + const Offset(-1.6, 1.6), o + const Offset(1.6, 1.6), o + const Offset(1.2, 3.8), o + const Offset(-1.2, 3.8)]), _f(const Color(0xFFC4603E)))
            ..drawLine(o + const Offset(0, 1.4), o + const Offset(0, -2.4), _z(f, 1.7))
            ..drawPath(Path()..moveTo(o.dx, o.dy + 0.2)..lineTo(o.dx + 2.1, o.dy + 0.2)..lineTo(o.dx + 2.1, o.dy - 1.2), _z(f, 1))
            ..drawPath(Path()..moveTo(o.dx, o.dy - 0.6)..lineTo(o.dx - 2, o.dy - 0.6)..lineTo(o.dx - 2, o.dy - 1.7), _z(f, 1))
            ..drawCircle(o + const Offset(0, -3.4), 0.65, _f(const Color(0xFFE2557A)));
        });
    }
    // Alt ist sie überall ein wenig: Flecken, dunkle Stellen, Papierbahnen mit einem Stoß.
    for (var i = 0; i < 7; i++) {
      final o = Offset(z.zwischen(r.left, r.right), z.zwischen(r.top, r.bottom));
      c.drawCircle(o, z.zwischen(5, 13), Paint()..shader = ui.Gradient.radial(o, 12, const [Color(0x1A5A3A1A), Color(0x005A3A1A)]));
    }
    for (var x = r.left + z.zwischen(12, 22); x < r.right; x += 23) {
      c
        ..drawLine(Offset(x, r.top), Offset(x, r.bottom), _z(const Color(0x33301C10), 0.14))
        ..drawLine(Offset(x + 0.16, r.top), Offset(x + 0.16, r.bottom), _z(const Color(0x33FFFFFF), 0.1));
    }
    c.restore();
  }

  /// Ein gerissenes Rechteck: [grob] sagt, wie weit der Rand ausfranst.
  static Path riss(Rect r, int samen, {double grob = 0.9, double mehr = 0}) {
    final z = MaterialZufall(samen), q = r.inflate(mehr), p = Path();
    var erst = true;
    void seite(Offset a, Offset b) {
      final l = (b - a).distance, n = math.max(4, (l / 1.7).round()), v = (b - a) / l, quer = Offset(-v.dy, v.dx);
      var weit = 0.0;
      for (var i = 0; i < n; i++) {
        weit = weit * 0.55 + z.zwischen(-grob, grob) * 0.7;
        final o = a + v * (l * (i + (i == 0 ? 0 : z.zwischen(-0.3, 0.3))) / n) + quer * weit;
        erst ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
        erst = false;
      }
    }

    seite(q.topLeft, q.topRight);
    seite(q.topRight, q.bottomRight);
    seite(q.bottomRight, q.bottomLeft);
    seite(q.bottomLeft, q.topLeft);
    return p..close();
  }

  /// Der Rand von [p] ist dort, wo er nicht am [feld] liegt, gerissen.
  static Path kante(List<Offset> p, Rect feld) {
    final w = Path();
    if (p.isEmpty) return w;
    bool amRand(Offset a, Offset b) => ((a.dx - b.dx).abs() < 0.01 && ((a.dx - feld.left).abs() < 0.02 || (a.dx - feld.right).abs() < 0.02)) || ((a.dy - b.dy).abs() < 0.01 && ((a.dy - feld.top).abs() < 0.02 || (a.dy - feld.bottom).abs() < 0.02));
    w.moveTo(p.first.dx, p.first.dy);
    for (var i = 0; i < p.length; i++) {
      final a = p[i], b = p[(i + 1) % p.length];
      if (!amRand(a, b)) {
        final l = (b - a).distance, n = (l / 1.4).floor(), quer = l < 0.01 ? Offset.zero : Offset(-(b - a).dy, (b - a).dx) / l;
        for (var k = 1; k < n; k++) {
          final o = Offset.lerp(a, b, k / n)!, w0 = math.sin(o.dx * 3.1 + o.dy * 2.3) * 0.5 + math.sin(o.dx * 7.7 - o.dy * 5.1) * 0.3;
          w.lineTo(o.dx + quer.dx * w0, o.dy + quer.dy * w0);
        }
      }
      w.lineTo(b.dx, b.dy);
    }
    return w..close();
  }

  static Path vieleckPfad(List<Offset> p) => p.length < 3 ? Path() : vieleck(p);

  /// Spiegelt alles an der Geraden [f]: So liegt umgelegtes Papier.
  static Float64List spiegel(Falz f) {
    final n = f.n;
    return Float64List.fromList([1 - 2 * n.dx * n.dx, -2 * n.dx * n.dy, 0, 0, -2 * n.dx * n.dy, 1 - 2 * n.dy * n.dy, 0, 0, 0, 0, 1, 0, 2 * f.d * n.dx, 2 * f.d * n.dy, 0, 1]);
  }

  static Offset gespiegelt(Offset p, Falz f) => p - f.n * (2 * (p.dx * f.n.dx + p.dy * f.n.dy - f.d));

  /// Das umgelegte Stück: die Rückseite des Papiers mit Kleister, an der Falz rund.
  static void lappen(Canvas c, Bogen b, Path loch, ui.Image? vorn, Rect vornOrt) {
    final f = b.falz, ab = b.ab;
    if (f == null || ab.length < 3) return;
    final drueben = vieleckPfad([for (final p in ab) gespiegelt(p, f)]);
    var tief = 0.0;
    for (final p in ab) {
      tief = math.max(tief, p.dx * f.n.dx + p.dy * f.n.dy - f.d);
    }
    // Der Schatten auf dem, was noch klebt.
    c.drawPath(
      drueben.shift(Offset(0.5, 0.9) * math.min(1.6, tief * 0.2)),
      Paint()
        ..color = const Color(0x66140A06)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 0.5 + math.min(1.4, tief * 0.12)),
    );
    final m = f.n * f.d;
    c
      ..save()
      ..transform(spiegel(f))
      ..clipPath(kante(ab, b.feld))
      ..clipPath(loch)
      ..drawRect(b.feld.inflate(3), Paint()..color = rueck);
    if (vorn != null) c.drawImageRect(vorn, Rect.fromLTWH(0, 0, vorn.width.toDouble(), vorn.height.toDouble()), vornOrt, Paint()..color = const Color(0x1FFFFFFF));
    // Kleister in alten Bürstenstrichen.
    for (var i = 0; i < 9; i++) {
      final y = b.feld.top + b.feld.height * (i + 0.5) / 9;
      c.drawPath(Path()..moveTo(b.feld.left, y)..quadraticBezierTo(b.feld.center.dx, y + (i.isEven ? 2.4 : -2), b.feld.right, y + 0.6), _z(const Color(0x22806030), 0.9));
    }
    // Über die Falz läuft das Licht, dahinter wird es dunkler.
    c
      ..drawRect(b.feld.inflate(3), Paint()..shader = ui.Gradient.linear(m, m + f.n * math.max(4, tief), const [Color(0x88402A14), Color(0x00FFFFFF), Color(0x66FFF6DC), Color(0x00FFFFFF), Color(0x33301C0C)], const [0, 0.12, 0.26, 0.5, 1]))
      ..drawPath(kante(ab, b.feld), _z(kern, 0.4))
      ..restore();
  }

  /// Ein Fähnchen mit der Jahreszahl, mit einem Nagel an den Rand gesteckt.
  static void faehnchen(Canvas c, Offset o, TextPainter t, double f) {
    if (f <= 0) return;
    final w = t.width + 1.8, h = t.height + 0.5;
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(f)
      ..rotate(-0.03);
    final p = Path()..addPolygon([Offset(-w / 2 - 0.9, 0), Offset(-w / 2, -h / 2), Offset(w / 2, -h / 2), Offset(w / 2, h / 2), Offset(-w / 2, h / 2)], true);
    Stift(c, 3).koerper(p, const Color(0xFFFBF2DC), h: 0.3, kante: 0.08);
    t.paint(c, Offset(-t.width / 2 + 0.2, -t.height / 2));
    c
      ..drawCircle(Offset(-w / 2 + 0.1, 0), 0.26, _f(const Color(0xFF7A5A2A)))
      ..drawCircle(Offset(-w / 2 + 0.03, -0.07), 0.1, _f(const Color(0xFFF6E2A4)))
      ..restore();
  }

  /// Ein Zettel mit einer Erinnerung.
  static void zettel(Canvas c, Rect r, int nr, {bool leuchtet = false, double hell = 0, bool nadel = true}) {
    final st = Stift(c, 40 + nr), p = riss(r, 70 + nr, grob: 0.16);
    st.koerper(p, const [Color(0xFFFBF1D8), Color(0xFFF6E8C8), Color(0xFFFFF6E2)][nr % 3], h: 0.45, glanz: 0.12, tief: 0.08, kante: 0.07);
    if (leuchtet) c.drawPath(p, _z(Color.fromRGBO(255, 196, 92, 0.45 + 0.5 * hell), 0.7));
    if (nadel) {
      final o = Offset(r.center.dx, r.top + 0.75);
      c
        ..drawCircle(o + const Offset(0.2, 0.3), 0.5, _f(const Color(0x55000000)))
        ..drawCircle(o, 0.52, _f(const Color(0xFFB4862E)))
        ..drawCircle(o - const Offset(0.16, 0.18), 0.18, _f(const Color(0xFFFFEDB4)));
    }
  }

  /// Ein Bleistiftstrich an der Wand, so hoch wie jemand einmal war.
  static void strich(Canvas c, Offset a, double lang, TextPainter t, double f) {
    if (f <= 0) return;
    const blei = Color(0xE6EDE6D2);
    final g = (f * 1.6).clamp(0.0, 1.0);
    // Der Untergrund tritt zurück, damit man die Schrift lesen kann.
    c.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTRB(a.dx - 1, a.dy - t.height * 0.6, a.dx + lang + t.width + 2, a.dy + t.height * 0.6), const Radius.circular(1.4)),
      Paint()
        ..color = Color.fromRGBO(18, 26, 62, 0.62 * f)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.9),
    );
    c
      ..drawPath(Path()..moveTo(a.dx, a.dy)..quadraticBezierTo(a.dx + lang * 0.5 * g, a.dy - 0.3, a.dx + lang * g, a.dy + 0.1), _z(blei, 0.34))
      ..drawPath(Path()..moveTo(a.dx, a.dy - 0.6)..lineTo(a.dx, a.dy + 0.6), _z(blei, 0.26));
    final s = ((f - 0.5) * 2).clamp(0.0, 1.0);
    if (s <= 0) return;
    c
      ..save()
      ..clipRect(Rect.fromLTWH(a.dx + lang + 0.8, a.dy - t.height, (t.width + 1) * s, t.height * 2));
    t.paint(c, Offset(a.dx + lang + 1.1, a.dy - t.height * 0.55));
    c.restore();
  }
}
