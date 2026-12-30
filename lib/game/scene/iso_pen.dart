import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:mordakte_core/mordakte_core.dart' show Pt, Rng;

import '../iso_math.dart';
import 'palette.dart';
import 'stempel.dart';

/// Weich auslaufende, gedrehte Ellipse um [m] (Schnee, Flecken, Schatten).
void weicherFleck(Canvas c, Offset m, double rx, double ry, double winkel, Color f, double alpha) {
  c.save();
  c.translate(m.dx, m.dy);
  c.rotate(winkel);
  c.scale(1, ry / rx);
  c.drawCircle(
    Offset.zero,
    rx,
    Paint()..shader = Gradient.radial(Offset.zero, rx, [withAlpha(f, alpha), withAlpha(f, alpha * 0.6), withAlpha(f, 0)], const [0, 0.5, 1]),
  );
  c.restore();
}

/// Wüstensand auf der Kachel [t]: weiche Mulden, Körner, wenige Steinchen und
/// auf Wunsch Windrippen, die überall in dieselbe Richtung laufen.
void wuestenSand(Canvas c, Pt t, Rng rng, Color a, Color b, {required bool rippen, required Stempelkasten stempel}) {
  double rx() => t.x + rng.nextDouble();
  double ry() => t.y + rng.nextDouble();
  final p = Paint();
  if (rng.chance(0.55)) {
    weicherFleck(c, Offset(rx(), ry()), 0.7 + rng.nextDouble() * 0.9, 0.22 + rng.nextDouble() * 0.2, -0.6 + rng.nextDouble() * 0.3,
        rng.chance(0.5) ? shade(a, 0.24) : shade(b, -0.22), 0.4);
  }
  if (rippen) {
    stempel.streu('rippen', t, rng, a, b, saum: 28, (c, rng) {
      final rippe = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 0.02;
      for (var i = 0; i < 5; i++) {
        final m = Offset(rng.nextDouble(), (i + rng.nextDouble()) / 5), l = 0.2 + rng.nextDouble() * 0.3;
        final weg = Path()
          ..moveTo(m.dx - l, m.dy + l * 0.55)
          ..quadraticBezierTo(m.dx - l * 0.1, m.dy - 0.03, m.dx + l, m.dy - l * 0.6);
        c.drawPath(weg, rippe..color = withAlpha(shade(b, -0.3), 0.26));
        c.drawPath(weg.shift(const Offset(-0.018, -0.018)), rippe..color = withAlpha(shade(a, 0.35), 0.24));
      }
    });
  }
  stempel.streu('sandkorn', t, rng, a, b, (c, rng) {
    for (var i = 0; i < 10; i++) {
      p.color = withAlpha(rng.chance(0.5) ? shade(a, 0.25) : shade(b, -0.25), 0.3);
      c.drawCircle(Offset(rng.nextDouble(), rng.nextDouble()), 0.01 + rng.nextDouble() * 0.014, p);
    }
  });
  if (rng.chance(0.16)) {
    final m = Offset(rx(), ry());
    c.drawCircle(m.translate(0.015, 0.015), 0.035, p..color = const Color(0x4D000000));
    c.drawCircle(m, 0.032, p..color = withAlpha(shade(b, 0.05), 0.95));
  }
}

/// Zeichenhilfe für Objekte auf einer Kachel.
///
/// Lokale Koordinaten (u, v, z): `u` läuft quer über die Vorderseite (links →
/// rechts, wie man sie sieht), `v` von hinten (0) nach vorne (1), `z` nach oben.
/// [east] = Vorderseite zeigt nach Osten statt nach Süden (Objekt an Westwand).
class IsoPen {
  final Canvas c;
  final double ox;
  final double oy;
  final bool east;

  IsoPen(this.c, this.ox, this.oy, {this.east = false});

  static const double rx = Iso.groundScale; // Pixel pro Kachel in der Ellipsen-Breite
  static const double ry = Iso.groundScale / 2;

  /// Holzmaserung auf den Flächen der Quader ([box]).
  bool maserung = false;

  double lx(double u, double v) => east ? v : u;
  double ly(double u, double v) => east ? 1 - u : v;

  /// Lokaler Punkt → Bildschirm.
  Offset p(double u, double v, double z) => Iso.toScreen(ox + lx(u, v), oy + ly(u, v), z);

  /// Tiefe eines lokalen Punkts (für die Reihenfolge von Teilen).
  double depth(double u, double v) => lx(u, v) + ly(u, v);

  /// Die sichtbare Seitenfläche liegt bei u1 (Süd-Orientierung) bzw. u0 (Ost).
  double sideU(double u0, double u1) => east ? u0 : u1;

  /// Zeichnet in der Ebene der Vorderseite bei Tiefe [v]: lokale Canvas-
  /// Koordinaten (u, z), z zeigt nach oben. Kreise werden zu Ellipsen in der Ebene.
  void onFront(double v, void Function() draw) => _onPlane(p(0, v, 0), p(1, v, 0), p(0, v, 1), draw);

  /// Wie [onFront], aber auf der sichtbaren Seitenfläche bei [u]: (v, z).
  void onSide(double u, void Function() draw) => _onPlane(p(u, 0, 0), p(u, 1, 0), p(u, 0, 1), draw);

  /// Matrix einer Ebene mit Ursprung [o] und den Richtungen [u] und [z].
  static Float64List ebene(Offset o, Offset u, Offset z) => Float64List.fromList([u.dx, u.dy, 0, 0, z.dx, z.dy, 0, 0, 0, 0, 1, 0, o.dx, o.dy, 0, 1]);

  void _onPlane(Offset o, Offset ua, Offset za, void Function() draw) {
    c.save();
    c.transform(ebene(o, ua - o, za - o));
    draw();
    c.restore();
  }

  /// Sammelt Teile und zeichnet sie von hinten nach vorne.
  final List<(double, void Function())> _parts = [];

  void part(double u, double v, void Function() draw) => _parts.add((depth(u, v), draw));

  void flush() {
    _parts.sort((a, b) => a.$1.compareTo(b.$1));
    for (final p in _parts) {
      p.$2();
    }
    _parts.clear();
  }

  /// Welt-lokaler Punkt (ohne Orientierung) → Bildschirm.
  Offset w(double x, double y, double z) => Iso.toScreen(ox + x, oy + y, z);

  void poly(List<Offset> pts, Paint paint) {
    final path = Path()..addPolygon(pts, true);
    c.drawPath(path, paint);
  }

  Paint fill(Color col) => Paint()..color = col;

  Paint stroke(Color col, double width) => Paint()
    ..color = col
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  /// Quader mit Ober-, Süd- und Ostseite.
  void box(
    double u0,
    double v0,
    double u1,
    double v1,
    double z0,
    double z1,
    Color col, {
    Color? top,
    Color? south,
    Color? eastC,
    bool drawTop = true,
    Color? edge,
  }) {
    final ax = lx(u0, v0), bx = lx(u1, v1);
    final ay = ly(u0, v0), by = ly(u1, v1);
    final x0 = ax < bx ? ax : bx, x1 = ax < bx ? bx : ax;
    final y0 = ay < by ? ay : by, y1 = ay < by ? by : ay;
    worldBox(x0, y0, x1, y1, z0, z1, col, top: top, south: south, eastC: eastC, drawTop: drawTop, edge: edge);
  }

  /// Quader in welt-lokalen Koordinaten.
  void worldBox(
    double x0,
    double y0,
    double x1,
    double y1,
    double z0,
    double z1,
    Color col, {
    Color? top,
    Color? south,
    Color? eastC,
    bool drawTop = true,
    Color? edge,
  }) {
    final sued = south ?? col, ost = eastC ?? shade(col, -0.28), oben = top ?? shade(col, 0.12);
    // Am Boden dunkler (Umgebungslicht), oben heller: Körper statt Farbflächen.
    final steht = z0 < 0.03 && z1 - z0 > 0.1;
    if (z1 > z0) {
      _seite(w(x0, y1, z1), w(x1, y1, z1), w(x1, y1, z0), w(x0, y1, z0), sued, steht);
      _seite(w(x1, y1, z1), w(x1, y0, z1), w(x1, y0, z0), w(x1, y1, z0), ost, steht);
    }
    if (drawTop) {
      final a = w(x0, y0, z1), b = w(x1, y0, z1), d = w(x1, y1, z1), e = w(x0, y1, z1);
      final halb = oben.a < 1;
      poly([a, b, d, e], halb ? fill(oben) : (Paint()..shader = Gradient.linear(a, d, [shade(oben, 0.1), shade(oben, -0.05)])));
      if (maserung) _masern(e, d, a - e, oben);
    }
    final kante = edge ?? (col.a < 1 ? null : withAlpha(shade(col, 0.5), 0.3));
    if (kante != null) {
      final e = stroke(kante, 0.8);
      c.drawLine(w(x0, y1, z1), w(x1, y1, z1), e);
      c.drawLine(w(x1, y1, z1), w(x1, y0, z1), e);
      if (z1 > z0) c.drawLine(w(x1, y1, z1), w(x1, y1, z0), e);
    }
  }

  /// Seitenfläche a–b (oben), c–d (unten) mit Verlauf quer zur Oberkante.
  void _seite(Offset ol, Offset or, Offset ur, Offset ul, Color col, bool steht) {
    if (col.a < 1) {
      poly([ol, or, ur, ul], fill(col));
      return;
    }
    // Verlauf parallel zur Kante, sonst entsteht je Kachel ein Sägezahn.
    final u = or - ol, z = ul - ol;
    final k = (z.dx * u.dx + z.dy * u.dy) / math.max(1e-6, u.distanceSquared);
    final n = z - u * k;
    poly(
      [ol, or, ur, ul],
      Paint()
        ..shader = Gradient.linear(
          ol,
          ol + n,
          [shade(col, 0.08), shade(col, -0.05), shade(col, steht ? -0.34 : -0.14)],
          const [0, 0.6, 1],
        ),
    );
    if (maserung) _masern(ol, or, z, col);
  }

  /// Feine Maserung entlang der langen Kante a–b, verteilt über [tief].
  void _masern(Offset a, Offset b, Offset tief, Color col) {
    final hoch = tief.distance, breit = (b - a).distance;
    if (hoch < 3 || breit < 3) return;
    final laengs = breit >= hoch;
    final p = stroke(withAlpha(shade(col, -0.5), 0.2), 0.5);
    final n = ((laengs ? hoch : breit) / 3.2).floor().clamp(1, 9);
    for (var i = 0; i < n; i++) {
      final t = (i + 0.5 + 0.28 * math.sin(i * 2.7 + a.dx)) / n;
      final s0 = 0.04 + 0.2 * (0.5 + 0.5 * math.sin(i * 5.1 + a.dy)), s1 = 0.96 - 0.25 * (0.5 + 0.5 * math.sin(i * 3.3 + b.dx));
      if (laengs) {
        final o = a + tief * t, r = b - a;
        c.drawLine(o + r * s0, o + r * s1, p);
      } else {
        final o = a + (b - a) * t;
        c.drawLine(o + tief * s0, o + tief * s1, p);
      }
    }
  }

  /// Viereck auf einer Vorderseiten-Ebene (Tiefe [v]).
  List<Offset> frontQuad(double u0, double u1, double z0, double z1, double v) =>
      [p(u0, v, z0), p(u1, v, z0), p(u1, v, z1), p(u0, v, z1)];

  void frontRect(double u0, double u1, double z0, double z1, double v, Paint paint) =>
      poly(frontQuad(u0, u1, z0, z1, v), paint);

  /// Viereck auf der Oberseite (Höhe [z]).
  List<Offset> topQuad(double u0, double v0, double u1, double v1, double z) =>
      [p(u0, v0, z), p(u1, v0, z), p(u1, v1, z), p(u0, v1, z)];

  void topRect(double u0, double v0, double u1, double v1, double z, Paint paint) =>
      poly(topQuad(u0, v0, u1, v1, z), paint);

  /// Ellipse auf einer horizontalen Ebene.
  Rect groundOval(double u, double v, double z, double r) {
    final o = p(u, v, z);
    return Rect.fromCenter(center: o, width: r * 2 * rx, height: r * 2 * ry);
  }

  void oval(double u, double v, double z, double r, Paint paint) => c.drawOval(groundOval(u, v, z, r), paint);

  /// Laubballen: unregelmäßiger Umriss aus Blattbüscheln, Licht von links
  /// oben, darauf einzelne helle und dunkle Blätter.
  void laub(double u, double v, double z, double r, Color col, Rng rng) {
    final m = p(u, v, z);
    final rw = r * rx, rh = r * Iso.unitZ * 0.94;
    final form = Path();
    const n = 11;
    final dreh = rng.nextDouble() * math.pi;
    final ecken = <Offset>[
      for (var i = 0; i < n; i++)
        () {
          final a = dreh + i / n * 2 * math.pi;
          final k = 0.9 + rng.nextDouble() * 0.16;
          return m + Offset(math.cos(a) * rw * k, math.sin(a) * rh * k);
        }(),
    ];
    form.moveTo(ecken[0].dx, ecken[0].dy);
    for (var i = 1; i <= n; i++) {
      final a = ecken[i - 1], b = ecken[i % n];
      final aus = Offset.lerp(a, b, 0.5)! - m;
      final q = m + aus * 1.26;
      form.quadraticBezierTo(q.dx, q.dy, b.dx, b.dy);
    }
    form.close();
    c.drawPath(form, stroke(withAlpha(shade(col, -0.62), 0.7), 1.1));
    c.drawPath(
      form,
      Paint()
        ..shader = Gradient.radial(m + Offset(-rw * 0.4, -rh * 0.5), rw * 1.75, [shade(col, 0.26), shade(col, 0.04), shade(col, -0.26), shade(col, -0.5)], const [0, 0.36, 0.68, 1]),
    );
    c.save();
    c.clipPath(form);
    for (var i = 0; i < 22; i++) {
      final a = rng.nextDouble() * 2 * math.pi, k = math.sqrt(rng.nextDouble()) * 0.98;
      final o = m + Offset(math.cos(a) * rw * k, math.sin(a) * rh * k);
      final licht = (-(o.dx - m.dx) / rw - (o.dy - m.dy) / rh) * 0.5;
      final hell = licht + (rng.nextDouble() - 0.5) * 0.5 > 0.1;
      c.save();
      c.translate(o.dx, o.dy);
      c.rotate(-0.7 + rng.nextDouble() * 1.4);
      c.drawOval(Rect.fromCenter(center: Offset.zero, width: 3.4, height: 1.7), Paint()..color = withAlpha(shade(col, hell ? 0.42 : -0.46), hell ? 0.5 : 0.42));
      c.restore();
    }
    c.restore();
  }

  /// Fugen von Quadermauerwerk auf Vorder- und Seitenfläche eines Quaders,
  /// dazu einzelne hellere und dunklere Steine.
  void quader(double u0, double v0, double u1, double v1, double z0, double z1, Color col, Rng rng, {double lage = 0.15, double stein = 0.3}) {
    void flaeche(double a, double b) {
      final n = ((z1 - z0) / lage).round().clamp(1, 20);
      final h = (z1 - z0) / n;
      final fuge = Paint()
        ..color = withAlpha(shade(col, -0.55), 0.55)
        ..strokeWidth = 0.012;
      final licht = Paint()
        ..color = withAlpha(shade(col, 0.5), 0.2)
        ..strokeWidth = 0.01;
      for (var i = 0; i < n; i++) {
        final z = z0 + i * h;
        var x = a - (i.isOdd ? stein * 0.5 : 0);
        while (x < b) {
          final w = stein * (0.8 + rng.nextDouble() * 0.4);
          final l = math.max(a, x), r = math.min(b, x + w);
          if (r > l) {
            final k = (rng.nextDouble() - 0.5) * 0.34;
            c.drawRect(Rect.fromLTRB(l, z, r, z + h), Paint()..color = k > 0 ? withAlpha(shade(col, 0.6), k * 0.7) : withAlpha(shade(col, -0.8), -k));
            if (r < b) c.drawLine(Offset(r, z), Offset(r, z + h), fuge);
            c.drawLine(Offset(l, z + h - 0.014), Offset(r, z + h - 0.014), licht);
          }
          x += w;
        }
        if (i > 0) c.drawLine(Offset(a, z), Offset(b, z), fuge);
      }
    }

    onFront(v1, () => flaeche(u0, u1));
    onSide(sideU(u0, u1), () => flaeche(v0, v1));
  }

  /// Stehender Zylinder.
  void cylinder(double u, double v, double r, double z0, double z1, Color col, {Color? top, double rTop = -1}) {
    final rt = rTop < 0 ? r : rTop;
    final b = p(u, v, z0), t = p(u, v, z1);
    final bw = r * rx, bh = r * ry, tw = rt * rx, th = rt * ry;
    final path = Path()
      ..moveTo(t.dx - tw, t.dy)
      ..lineTo(b.dx - bw, b.dy)
      ..arcToPoint(Offset(b.dx + bw, b.dy), radius: Radius.elliptical(bw, bh), clockwise: false)
      ..lineTo(t.dx + tw, t.dy)
      ..close();
    final paint = Paint()
      ..shader = Gradient.linear(
        Offset(b.dx - bw, 0),
        Offset(b.dx + bw, 0),
        [shade(col, -0.04), shade(col, 0.24), col, shade(col, -0.42), shade(col, -0.3)],
        const [0.0, 0.24, 0.5, 0.88, 1.0],
      );
    c.drawPath(path, paint);
    c.drawOval(Rect.fromCenter(center: t, width: tw * 2, height: th * 2), fill(top ?? shade(col, 0.15)));
  }

  /// Kugel/Blob mit Glanzlicht.
  void sphere(double u, double v, double z, double r, Color col, {double squash = 1}) {
    final o = p(u, v, z);
    final rad = r * rx;
    final rect = Rect.fromCenter(center: o, width: rad * 2, height: rad * 2 * squash);
    c.drawOval(
      rect,
      Paint()
        ..shader = Gradient.radial(
          o.translate(-rad * 0.35, -rad * 0.4 * squash),
          rad * 1.3,
          [shade(col, 0.22), col, shade(col, -0.4)],
          const [0.0, 0.5, 1.0],
        ),
    );
  }
}
