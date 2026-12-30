import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:mordakte_core/mordakte_core.dart' show Pt, Rng;

import '../iso_math.dart';
import 'iso_pen.dart';
import 'palette.dart';
import 'verteiler.dart';

/// Das Moor vor dem Herrenhaus (Kulisse `moor`): Hochwasser steht zwischen
/// Schilf und Grasbulten, die Auffahrt verschwindet auf der Brücke darin.
///
/// Wasser, Ufer und Brücke sind gebacken; nur Regenringe und Irrlichter
/// bewegen sich ([leben]).
class Moor {
  Moor(this.w, this.h, this.reichweite, this.pal, this.deckkraft, {required this.regen});

  /// Größe der Karte in Kacheln.
  final int w, h, reichweite;
  final ScenePalette pal;
  final double Function(num d) deckkraft;
  final bool regen;

  static const _schwarz = Color(0xFF000000);
  static const _tief = Color(0xFF1C2E3B), _flach = Color(0xFF4C6157), _schlamm = Color(0xFF231C16), _himmel = Color(0xFF8FA6BC);

  /// Obere und untere Kante der Auffahrt und Beginn der Brücke.
  int get wegOben => h + 3;
  int get wegUnten => h + 5;
  int get brueckeX => w + 3;

  /// Wassertiefe in Kacheln vom Ufer; negativ an Land. Rauschen macht aus der
  /// Kante Buchten, Pfützen und Inseln.
  double tiefe(double x, double y) {
    final ost = x - (w + 4.2), sued = y - (h + 8.0);
    // Weiche Ecke statt eines rechten Winkels.
    final k = (0.5 + 0.5 * (ost - sued) / 5).clamp(0.0, 1.0);
    final weich = sued + (ost - sued) * k + 5 * k * (1 - k);
    return weich + 1.5 * math.sin(x * 0.62 + 0.9 * math.sin(y * 0.37)) * math.sin(y * 0.55 + 1.3) + 0.5 * math.sin(x * 1.45 + 2) * math.sin(y * 1.3 + x * 0.4);
  }

  double _abstand(Offset p) => math.max(math.max(p.dx - w, p.dy - h), math.max(-p.dx, -p.dy)) + 0.5;

  static double _stufe(double a, double b, double v) {
    final t = ((v - a) / (b - a)).clamp(0.0, 1.0);
    return t * t * (3 - 2 * t);
  }

  /// Zeichnet Schlamm und Wasser auf den Kacheln [tiles] (Bodenkoordinaten).
  void male(Canvas c, List<Pt> tiles) {
    final nah = [for (final t in tiles) if (tiefe(t.x + 0.5, t.y + 0.5) > -2.6) t];
    if (nah.isEmpty) return;
    _bruecke(c);
    _netz(c, nah);
    for (final t in nah) {
      _spiegel(c, t);
    }
  }

  /// Feines Netz mit weichem Ufer: Schlamm, flaches, tiefes Wasser.
  void _netz(Canvas c, List<Pt> alle) => Verteiler.inBloecken(c, alle, (tiles) {
    const n = 5;
    final pos = Float32List(tiles.length * n * n * 12);
    final farben = Int32List(tiles.length * n * n * 6);
    var k = 0, f = 0;
    int farbe(double x, double y) {
      final t = tiefe(x, y);
      final wasser = _stufe(-0.06, 0.12, t);
      final f = mix(_schlamm, mix(_flach, _tief, _stufe(0.1, 2.4, t)), wasser);
      // Auf der Brücke steht das Wasser zunächst nur knöcheltief.
      var a = mix(const Color(0x00000000), f, 1).a;
      a = _stufe(-1.1, -0.1, t) * 0.55 * (1 - wasser) + wasser * 0.96;
      if (y > wegOben - 0.6 && y < wegUnten + 0.6) a *= _stufe(brueckeX + 0.4, brueckeX + 3.6, x);
      return withAlpha(f, a).toARGB32();
    }

    for (final t in tiles) {
      final e = [for (var j = 0; j <= n; j++) for (var i = 0; i <= n; i++) farbe(t.x + i / n, t.y + j / n)];
      for (var j = 0; j < n; j++) {
        for (var i = 0; i < n; i++) {
          final x0 = t.x + i / n, y0 = t.y + j / n, x1 = t.x + (i + 1) / n, y1 = t.y + (j + 1) / n;
          final a = e[j * (n + 1) + i], b = e[j * (n + 1) + i + 1], d = e[(j + 1) * (n + 1) + i + 1], g = e[(j + 1) * (n + 1) + i];
          for (final (x, y, col) in [(x0, y0, a), (x1, y0, b), (x1, y1, d), (x0, y0, a), (x1, y1, d), (x0, y1, g)]) {
            pos[k++] = x;
            pos[k++] = y;
            farben[f++] = col;
          }
        }
      }
    }
    final v = Vertices.raw(VertexMode.triangles, pos, colors: farben);
    c.drawVertices(v, BlendMode.dst, Paint());
    v.dispose();
  });

  /// Himmel im Wasser: matte Streifen quer zum Blick, dazu Entengrütze.
  void _spiegel(Canvas c, Pt t) {
    final rng = Rng((t.x * 73856093) ^ (t.y * 19349663) ^ 0x6d6f6f72);
    for (var i = 0; i < 4; i++) {
      final o = Offset(t.x + rng.nextDouble(), t.y + rng.nextDouble());
      final d = tiefe(o.dx, o.dy);
      if (d < 0.3 || o.dy > wegOben - 1 && o.dy < wegUnten + 1 && o.dx < brueckeX + 4) continue;
      final l = 0.3 + rng.nextDouble() * 0.9;
      // Im Bild waagerecht heißt auf dem Boden schräg.
      weicherFleck(c, o, l, 0.05 + rng.nextDouble() * 0.06, -math.pi / 4, _himmel, 0.16 + rng.nextDouble() * 0.26);
    }
    for (var i = 0; i < 9; i++) {
      final o = Offset(t.x + rng.nextDouble(), t.y + rng.nextDouble());
      final d = tiefe(o.dx, o.dy);
      if (d < 0.1 || d > 1.1) continue;
      c.drawOval(Rect.fromCenter(center: o, width: 0.05 + rng.nextDouble() * 0.05, height: 0.05), Paint()..color = withAlpha(const Color(0xFF7F9A4E), 0.55));
    }
  }

  /// Gepflasterte Fahrbahn der Brücke; das Wasser liegt darüber.
  void _bruecke(Canvas c) {
    const stein = Color(0xFF6A655D);
    final x0 = brueckeX - 0.4, x1 = brueckeX + 5.5;
    c.drawRect(Rect.fromLTRB(x0, wegOben - 0.15, x1, wegUnten + 0.15), Paint()..color = shade(stein, -0.5));
    final p = Paint();
    var reihe = 0;
    for (var x = x0; x < x1; x += 0.24, reihe++) {
      final rng = Rng(reihe * 7919 + 5);
      for (var y = wegOben - 0.12 - (reihe.isOdd ? 0.16 : 0); y < wegUnten + 0.1; y += 0.33) {
        c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x + 0.015, y + 0.015, 0.21, 0.3), const Radius.circular(0.05)), p..color = shade(stein, (rng.nextDouble() - 0.55) * 0.34));
      }
    }
  }

  // --- Dinge -----------------------------------------------------------------

  /// Brüstung der Brücke auf einer Kachel: Zum Fluss hin versinkt sie.
  void bruestung(IsoPen pen, int x, Rng rng) {
    const stein = Color(0xFF7A756B);
    final v = pen.oy < wegOben ? 0.62 : 0.02;
    for (var i = 0; i < 2; i++) {
      final weit = x + i * 0.5 - brueckeX;
      final hoch = 0.56 - math.max(0, weit - 0.8) * 0.13;
      if (hoch <= 0.04) continue;
      pen.box(i * 0.5 + 0.01, v, i * 0.5 + 0.49, v + 0.36, 0, hoch, stein, top: shade(stein, 0.2));
      pen.quader(i * 0.5 + 0.01, v, i * 0.5 + 0.49, v + 0.36, 0, hoch, stein, rng, lage: 0.14, stein: 0.24);
      if (weit > 1.2) {
        // Wasserlinie mit etwas Schaum.
        pen.c.drawLine(pen.p(i * 0.5, v + 0.38, 0), pen.p(i * 0.5 + 0.5, v + 0.38, 0), pen.stroke(const Color(0x88C6D6DA), 1.2));
      }
    }
  }

  /// Pfeiler am Kopf der Brücke mit einer brennenden Laterne.
  void pfeiler(IsoPen pen, Rng rng) {
    const stein = Color(0xFF837D72), eisen = Color(0xFF24262A), glas = Color(0xFFFFDFA0);
    final c = pen.c;
    pen.box(0.2, 0.2, 0.8, 0.8, 0, 1.0, stein);
    pen.quader(0.2, 0.2, 0.8, 0.8, 0, 1.0, stein, rng, lage: 0.17, stein: 0.3);
    pen.box(0.12, 0.12, 0.88, 0.88, 1.0, 1.1, shade(stein, 0.1), top: shade(stein, 0.28));
    pen.box(0.42, 0.42, 0.58, 0.58, 1.1, 1.18, eisen);
    pen.box(0.38, 0.38, 0.62, 0.62, 1.18, 1.46, glas, top: eisen, south: glas, eastC: shade(glas, -0.12), edge: eisen);
    final s = pen.p(0.5, 0.5, 1.62);
    pen.poly([pen.p(0.33, 0.67, 1.46), pen.p(0.67, 0.67, 1.46), s], pen.fill(eisen));
    pen.poly([pen.p(0.67, 0.67, 1.46), pen.p(0.67, 0.33, 1.46), s], pen.fill(shade(eisen, -0.3)));
    final m = pen.p(0.5, 0.6, 1.32);
    c.drawCircle(m, 13, Paint()..shader = Gradient.radial(m, 13, const [Color(0x77FFD68A), Color(0x00FFD68A)]));
  }

  /// Schilf mit Rohrkolben.
  void schilf(IsoPen pen, Rng rng) {
    final c = pen.c;
    pen.oval(0.5, 0.55, 0, 0.34, pen.fill(withAlpha(_schwarz, 0.28)));
    final n = 13 + rng.nextInt(7);
    final halme = [for (var i = 0; i < n; i++) (0.16 + rng.nextDouble() * 0.68, 0.2 + rng.nextDouble() * 0.6)]..sort((a, b) => (a.$1 + a.$2).compareTo(b.$1 + b.$2));
    for (final (u, v) in halme) {
      final hoch = 0.42 + rng.nextDouble() * 0.5, neig = (rng.nextDouble() - 0.35) * 9;
      final fuss = pen.p(u, v, 0), kopf = pen.p(u, v, hoch).translate(neig, 0);
      final f = mix(const Color(0xFF6F7A44), const Color(0xFFB39A5E), rng.nextDouble());
      c.drawPath(
        Path()
          ..moveTo(fuss.dx, fuss.dy)
          ..quadraticBezierTo(fuss.dx, (fuss.dy + kopf.dy) / 2, kopf.dx, kopf.dy),
        pen.stroke(shade(f, -0.1), 1.1),
      );
      if (rng.chance(0.45)) {
        c.drawLine(kopf.translate(-neig * 0.06, 7), kopf, pen.stroke(const Color(0xFF4A2E1C), 2.6));
      } else {
        // Langes Blatt, das zur Seite hängt.
        final m = Offset.lerp(fuss, kopf, 0.55)!;
        final s = rng.chance(0.5) ? 1.0 : -1.0;
        c.drawPath(
          Path()
            ..moveTo(m.dx, m.dy)
            ..quadraticBezierTo(m.dx + 4 * s, m.dy - 9, m.dx + 9 * s, m.dy - 4),
          pen.stroke(shade(f, 0.08), 1),
        );
      }
    }
  }

  /// Bult: ein Büschel aus fahlem Gras, das aus dem Wasser ragt.
  void bult(IsoPen pen, Rng rng) {
    final c = pen.c;
    pen.oval(0.5, 0.56, 0, 0.3, pen.fill(withAlpha(_schwarz, 0.35)));
    pen.oval(0.5, 0.5, 0.04, 0.26, pen.fill(const Color(0xFF3B3A24)));
    for (var i = 0; i < 26; i++) {
      final w = math.pi * (0.06 + 0.88 * rng.nextDouble());
      final o = pen.p(0.5, 0.5, 0.06) + Offset((rng.nextDouble() - 0.5) * 12, (rng.nextDouble() - 0.5) * 5);
      final l = 9 + rng.nextDouble() * 10;
      final z = o + Offset(math.cos(w) * l, -math.sin(w) * l * 0.9);
      c.drawPath(
        Path()
          ..moveTo(o.dx, o.dy)
          ..quadraticBezierTo(o.dx + math.cos(w) * l * 0.3, o.dy - l * 0.8, z.dx, z.dy + 3),
        pen.stroke(shade(mix(const Color(0xFF75703E), const Color(0xFFB7A66C), rng.nextDouble()), -0.12), 1.1),
      );
    }
  }

  /// Abgestorbener Baum: kahle, krumme Äste.
  void moorbaum(IsoPen pen, Rng rng) {
    final c = pen.c;
    pen.oval(0.5, 0.56, 0, 0.36, pen.fill(withAlpha(_schwarz, 0.35)));
    const holz = Color(0xFF4C443D);
    void ast(Offset a, double winkel, double l, double dick, int tiefe) {
      final biege = (rng.nextDouble() - 0.5) * 0.7;
      final m = a + Offset(math.cos(winkel), -math.sin(winkel)) * l * 0.5;
      final e = m + Offset(math.cos(winkel + biege), -math.sin(winkel + biege)) * l * 0.5;
      final weg = Path()
        ..moveTo(a.dx, a.dy)
        ..quadraticBezierTo(m.dx, m.dy, e.dx, e.dy);
      c.drawPath(weg, pen.stroke(shade(holz, -0.35), dick));
      c.drawPath(weg.shift(Offset(-dick * 0.22, 0)), pen.stroke(shade(holz, 0.18), dick * 0.35));
      if (tiefe == 0) return;
      final n = tiefe >= 3 ? 3 : 2;
      for (var i = 0; i < n; i++) {
        final s = i.isEven ? 1.0 : -1.0;
        ast(Offset.lerp(m, e, 0.35 + 0.65 * (i + 1) / n)!, winkel + biege + s * (0.35 + rng.nextDouble() * 0.6), l * (0.62 + rng.nextDouble() * 0.16), dick * 0.58, tiefe - 1);
      }
    }

    ast(pen.p(0.5, 0.52, 0), math.pi / 2 + (rng.nextDouble() - 0.5) * 0.4, 34, 6.5, 4);
  }

  /// Abgestellte Kutsche mit Lederverdeck; die Pferde stehen längst im Stall.
  void kutsche(IsoPen pen, Color lack) {
    final c = pen.c;
    const gold = Color(0xFFB99A52), leder = Color(0xFF1D1A1C), eisen = Color(0xFF2B2521);
    void rad(double u, double v, double r) {
      pen.onFront(v, () {
        final m = Offset(u, r);
        Paint s(Color f, double b) => Paint()
          ..color = f
          ..style = PaintingStyle.stroke
          ..strokeWidth = b;
        c.drawCircle(m.translate(0.03, 0), r, s(shade(eisen, -0.5), 0.05));
        for (var i = 0; i < 10; i++) {
          final a = i / 10 * math.pi * 2 + 0.2;
          c.drawLine(m, m + Offset(math.cos(a), math.sin(a)) * r, s(shade(lack, 0.15), 0.022));
        }
        c.drawCircle(m, r, s(eisen, 0.055));
        c.drawCircle(m, r - 0.02, s(gold, 0.012));
        c.drawCircle(m, 0.05, Paint()..color = gold);
      });
    }

    weicherFleck(c, pen.p(0.6, 0.62, 0), 66, 27, 0.2, _schwarz, 0.6);
    rad(-0.12, 0.14, 0.36);
    rad(1.12, 0.14, 0.28);
    // Deichsel, vorn abgelegt.
    c.drawLine(pen.p(1.3, 0.5, 0.26), pen.p(2.3, 0.5, 0.05), pen.stroke(const Color(0xFF4A3423), 2.6));
    c.drawLine(pen.p(2.24, 0.3, 0.07), pen.p(2.24, 0.7, 0.07), pen.stroke(const Color(0xFF4A3423), 2));
    pen.box(-0.2, 0.3, 1.3, 0.7, 0.3, 0.38, eisen);
    // Kasten mit geschwungenem Boden.
    pen.box(0.02, 0.16, 0.86, 0.84, 0.4, 0.78, lack, top: shade(lack, -0.45));
    pen.onFront(0.84, () {
      c.drawPath(
        Path()
          ..moveTo(0.02, 0.4)
          ..quadraticBezierTo(0.44, 0.27, 0.86, 0.4)
          ..close(),
        Paint()..color = shade(lack, -0.2),
      );
      final linie = Paint()
        ..color = gold
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.014;
      c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(0.3, 0.42, 0.62, 0.75), const Radius.circular(0.03)), linie);
      c.drawLine(const Offset(0.02, 0.765), const Offset(0.86, 0.765), linie);
      c.drawCircle(const Offset(0.57, 0.6), 0.018, Paint()..color = gold);
    });
    // Verdeck aus Leder, hinten hochgeklappt.
    pen.box(-0.02, 0.14, 0.56, 0.86, 0.78, 1.2, leder, top: shade(leder, 0.16));
    pen.onFront(0.86, () {
      for (final u in const [0.12, 0.27, 0.42]) {
        c.drawLine(Offset(u, 0.79), Offset(u + 0.02, 1.19), Paint()..color = const Color(0x55A09AA0)..strokeWidth = 0.012);
      }
      c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(0.17, 0.9, 0.36, 1.08), const Radius.circular(0.05)), Paint()..color = const Color(0xFF2F3B46));
    });
    // Kutschbock.
    pen.box(0.9, 0.2, 1.2, 0.8, 0.38, 0.72, shade(lack, -0.12), top: const Color(0xFF6B2E2A));
    pen.box(0.86, 0.2, 0.92, 0.8, 0.72, 0.98, leder);
    c.drawLine(pen.p(1.2, 0.5, 0.42), pen.p(1.38, 0.5, 0.6), pen.stroke(shade(lack, -0.3), 5));
    rad(-0.12, 0.92, 0.36);
    rad(1.12, 0.92, 0.28);
    final l = pen.p(0.84, 0.92, 0.9);
    c.drawCircle(l, 9, Paint()..shader = Gradient.radial(l, 9, const [Color(0x88FFCE7E), Color(0x00FFCE7E)]));
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: l, width: 5, height: 7), const Radius.circular(1.2)), Paint()..color = gold);
    c.drawRect(Rect.fromCenter(center: l, width: 3, height: 4.4), Paint()..color = const Color(0xFFFFE6A8));
  }

  // --- Bewegt ----------------------------------------------------------------

  late final List<(Offset, double, double)> _ringe = () {
    final rng = Rng(0x72696e67);
    final liste = <(Offset, double, double)>[];
    for (var i = 0; i < 1600 && liste.length < 130; i++) {
      final p = Offset(rng.nextDouble() * (w + 2 * reichweite) - reichweite, rng.nextDouble() * (h + 2 * reichweite) - reichweite);
      final k = deckkraft(_abstand(p));
      if (k < 0.2 || tiefe(p.dx, p.dy) < 0.35 || p.dy > wegOben - 1 && p.dy < wegUnten + 1) continue;
      liste.add((Iso.toScreen(p.dx, p.dy), k, rng.nextDouble()));
    }
    return liste;
  }();

  late final List<(Offset, double, double)> _irrlichter = [
    for (final (dx, dy, ph) in const [(6.2, 4.0, 0.0), (7.4, 11.0, 2.1), (5.6, 17.5, 4.4)])
      if (tiefe(w + dx, dy) > 0.2) (Offset(w + dx, dy), deckkraft(_abstand(Offset(w + dx, dy))), ph),
    for (final (x, dy, ph) in const [(6.0, 10.4, 1.2), (19.0, 9.8, 3.3)]) (Offset(x, h + dy), deckkraft(_abstand(Offset(x, h + dy))), ph),
  ];

  /// Regenringe auf dem Wasser und ferne Irrlichter über dem Moor.
  void leben(Canvas c, Rect cull, double t) {
    if (regen) {
      final p = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8;
      for (final (o, k, ph) in _ringe) {
        if (!cull.contains(o)) continue;
        final z = (t * 0.9 + ph * 7) % 1.7;
        if (z > 1) continue;
        c.drawOval(Rect.fromCenter(center: o, width: 3 + 15 * z, height: 1.5 + 7.5 * z), p..color = Color.fromRGBO(176, 200, 214, (1 - z) * 0.5 * k));
      }
    }
    final p = Paint()..blendMode = BlendMode.plus;
    for (final (o, k, ph) in _irrlichter) {
      final m = Iso.toScreen(o.dx + 0.9 * math.sin(t * 0.17 + ph), o.dy + 0.7 * math.sin(t * 0.23 + ph * 1.7), 0.45 + 0.16 * math.sin(t * 0.8 + ph));
      if (!cull.inflate(24).contains(m)) continue;
      final a = k * (0.35 + 0.3 * math.sin(t * 0.6 + ph * 2.3)).clamp(0.0, 1.0);
      if (a < 0.03) continue;
      p.shader = Gradient.radial(m, 20, [Color.fromRGBO(170, 235, 200, a), Color.fromRGBO(90, 190, 160, a * 0.35), const Color(0x005ABEA0)], const [0, 0.3, 1]);
      c.drawCircle(m, 20, p);
    }
  }
}
