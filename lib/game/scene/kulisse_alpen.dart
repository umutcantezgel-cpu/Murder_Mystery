import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:mordakte_core/mordakte_core.dart' show Rng;

import '../iso_math.dart';
import 'iso_pen.dart';
import 'palette.dart';

/// Die Alpen um den stehenden Zug (Kulisse `gleis`): Im Westen und Norden
/// steigt der Berg auf, die Gleise kommen aus zwei Tunneln.
///
/// Der Berg ist ein Höhenfeld aus kleinen Dreiecken, beleuchtet nach ihrer
/// Neigung: Auf flachen Stellen liegt Schnee, steile sind Fels.
class Alpen {
  Alpen(this.w, this.h, this.reichweite, this.pal, this.deckkraft, {required this.tunnel});

  /// Größe der Karte in Kacheln.
  final int w, h, reichweite;
  final ScenePalette pal;
  final double Function(num d) deckkraft;

  /// Mitten der Gleise, die im Westen in den Berg führen.
  final List<double> tunnel;

  /// Hier beginnt der Berg.
  static const double fussWest = -7.2, fussNord = -9.0;

  static const _weiss = Color(0xFFE8EFF8), _fels = Color(0xFF5B6070), _schwarz = Color(0xFF000000);

  static double _rausch(double x, double y) {
    double g(int i, int j) {
      var n = (i * 374761393 + j * 668265263) & 0x7fffffff;
      n = ((n ^ (n >> 13)) * 1274126177) & 0x7fffffff;
      return (n & 0xffff) / 0xffff;
    }

    final i = x.floor(), j = y.floor();
    final fx = x - i, fy = y - j;
    final sx = fx * fx * (3 - 2 * fx), sy = fy * fy * (3 - 2 * fy);
    final a = g(i, j), b = g(i + 1, j), c = g(i, j + 1), d = g(i + 1, j + 1);
    return a + (b - a) * sx + (c - a) * sy + (a - b - c + d) * sx * sy;
  }

  /// Höhe des Berges über dem Boden, 0 davor.
  double hoehe(double x, double y) {
    final west = fussWest - x + 1.1 * (_rausch(y * 0.5 + 9, 3) - 0.5);
    final nord = fussNord - y + 1.6 * (_rausch(x * 0.42, 7) - 0.5);
    final m = math.max(west, nord) + 0.55 * math.max(0.0, math.min(west, nord));
    if (m <= 0) return 0;
    // Grate: scharfe Kämme aus gefaltetem Rauschen.
    final grat = 1 - (2 * _rausch(x * 0.34 + 20, y * 0.34 + 4) - 1).abs();
    final fein = 1 - (2 * _rausch(x * 0.9 + 3, y * 0.9 + 50) - 1).abs();
    final steil = 1 - math.exp(-m * 0.55);
    return steil * (2.2 + 2.7 * grat * grat + 0.75 * fein) * math.min(1, 0.35 + m * 0.5) + m * 0.12;
  }

  /// Gehört die Stelle zum Berg oder zu einem Tunnelmund davor?
  bool belegt(double x, double y) => hoehe(x, y) > 0 || x < fussWest + 1.6 || y < fussNord + 0.6;

  double _abstand(double x, double y) => math.max(math.max(x - w, y - h), math.max(-x, -y)) + 0.5;

  /// Fläche des Bergs im Bild (für die Bildstücke der Kulisse).
  late final Rect feld = () {
    final r = reichweite.toDouble();
    return Rect.fromLTRB(Iso.sx(-r, h + r) - 8, Iso.sy(-r, -r) - 6.5 * Iso.unitZ, Iso.sx(w + r, -r) + 8, Iso.sy(-r + 9, h + r) + 8);
  }();

  late final Vertices _netz = () {
    const n = 0.3;
    final r = reichweite - 0.6;
    final pos = <double>[], farben = <int>[];
    final hell = const Offset(-0.75, 0.35); // Licht von links vorn
    final hoehen = <(int, int), double>{};
    double ho(int i, int j) => hoehen[(i, j)] ??= hoehe(i * n, j * n);
    int farbe(int i, int j) {
      final x = i * n, y = j * n;
      final dx = (ho(i + 1, j) - ho(i - 1, j)) / (2 * n), dy = (ho(i, j + 1) - ho(i, j - 1)) / (2 * n);
      final laenge = math.sqrt(dx * dx + dy * dy + 1);
      final licht = ((-dx * hell.dx - dy * hell.dy) * 0.55 + 0.75) / laenge;
      final steil = math.sqrt(dx * dx + dy * dy);
      final korn = _rausch(x * 2.3 + 70, y * 2.3 + 11);
      final ader = _rausch(x * 4.1 + 13, y * 4.1 + 29);
      final schnee = 1 - ((steil + (korn - 0.5) * 1.3 + (ader - 0.5) * 0.9 - 1.25) / 0.34).clamp(0.0, 1.0);
      final f = mix(shade(_fels, (korn - 0.5) * 0.4 + (ader - 0.5) * 0.5), _weiss, schnee);
      final beleuchtet = shade(mix(f, const Color(0xFF6F86B4), schnee * 0.28 * (1 - licht).clamp(0.0, 1.0)), ((licht - 0.5) * 1.1).clamp(-0.5, 0.14));
      // In die Nacht: unten sichtbar, nach hinten und oben dunkler.
      // Am Fuß geht er weich in den Schnee davor über.
      final d = deckkraft(math.max(0, _abstand(x, y) - 4.5));
      return withAlpha(mix(mix(pal.background, _schwarz, 0.3), beleuchtet, d * (1 - 0.05 * ho(i, j))), (ho(i, j) * 2.2).clamp(0.0, 1.0)).toARGB32();
    }

    final farbig = <(int, int), int>{};
    int fa(int i, int j) => farbig[(i, j)] ??= farbe(i, j);
    final i0 = (-r / n).ceil(), i1 = ((w + r) / n).floor(), j0 = (-r / n).ceil(), j1 = ((h + r) / n).floor();
    // Von hinten nach vorn: Vordere Hänge verdecken hintere.
    for (var s = i0 + j0; s < i1 + j1; s++) {
      for (var i = math.max(i0, s - j1 + 1); i < i1 && s - i >= j0; i++) {
        final j = s - i;
        if (j >= j1) continue;
        final a = ho(i, j), b = ho(i + 1, j), d = ho(i + 1, j + 1), e = ho(i, j + 1);
        if (a + b + d + e == 0) continue;
        void ecke(int k, int l, double z) {
          final p = Iso.toScreen(k * n, l * n, z);
          pos
            ..add(p.dx)
            ..add(p.dy);
          farben.add(fa(k, l));
        }

        ecke(i, j, a);
        ecke(i + 1, j, b);
        ecke(i + 1, j + 1, d);
        ecke(i, j, a);
        ecke(i + 1, j + 1, d);
        ecke(i, j + 1, e);
      }
    }
    return Vertices.raw(VertexMode.triangles, Float32List.fromList(pos), colors: Int32List.fromList(farben));
  }();

  /// Zeichnet Berg und Tunnel in Bildkoordinaten.
  void male(Canvas c) {
    c.drawVertices(_netz, BlendMode.dst, Paint());
    for (final yc in tunnel) {
      _tunnel(c, yc);
    }
  }

  void dispose() => _netz.dispose();

  /// Gemauerter Tunnelmund, nach Osten offen. [yc] ist die Mitte des Gleises.
  void _tunnel(Canvas c, double yc) {
    const breit = 2.15, hoch = 3.25, x0 = fussWest - 0.5, x1 = fussWest + 0.5;
    final stein = mix(const Color(0xFF7B7A80), pal.fog, 0.12);
    final pen = IsoPen(c, 0, 0);
    final rng = Rng((yc * 100).round() + 77);
    // Futtermauer links und rechts, die den Schnee hält.
    pen.worldBox(x0, yc - breit - 1.3, x1 - 0.15, yc - breit, 0, 2.1, shade(stein, -0.12));
    pen.worldBox(x0, yc - breit, x1, yc + breit, 0, hoch, stein);
    c.save();
    // Ebene der Ostseite: waagerecht y, senkrecht z.
    final o = Iso.toScreen(x1, 0), uy = Iso.toScreen(x1, 1) - o;
    c.transform(Float64List.fromList([uy.dx, uy.dy, 0, 0, 0, -Iso.unitZ, 0, 0, 0, 0, 1, 0, o.dx, o.dy, 0, 1]));
    final ost = shade(stein, -0.2);
    final fuge = Paint()
      ..color = withAlpha(shade(ost, -0.6), 0.5)
      ..strokeWidth = 0.02;
    var lage = 0;
    for (var z = 0.0; z < hoch - 0.05; z += 0.26, lage++) {
      c.drawLine(Offset(yc - breit, z), Offset(yc + breit, z), fuge);
      for (var y = yc - breit + (lage.isOdd ? 0.25 : 0.0); y < yc + breit; y += 0.5) {
        c.drawLine(Offset(y, z), Offset(y, math.min(hoch, z + 0.26)), fuge);
        if (rng.chance(0.3)) c.drawRect(Rect.fromLTRB(y, z, math.min(yc + breit, y + 0.5), z + 0.26), Paint()..color = rng.chance(0.5) ? withAlpha(_weiss, 0.07) : withAlpha(_schwarz, 0.12));
      }
    }
    // Bogen: Keilsteine, dahinter Schwärze.
    Path bogen(double r, double kaempfer) => Path()
      ..moveTo(yc - r, 0)
      ..lineTo(yc - r, kaempfer)
      ..arcTo(Rect.fromCircle(center: Offset(yc, kaempfer), radius: r), math.pi, -math.pi, false)
      ..lineTo(yc + r, 0)
      ..close();
    c.drawPath(bogen(1.72, 1.2), Paint()..color = shade(stein, 0.02));
    for (var i = 0; i <= 14; i++) {
      final a = i / 14 * math.pi;
      final r = Offset(math.cos(a), math.sin(a));
      c.drawLine(Offset(yc, 1.2) + r * 1.44, Offset(yc, 1.2) + r * 1.72, fuge..strokeWidth = 0.03);
    }
    c.drawPath(
      bogen(1.44, 1.2),
      Paint()..shader = Gradient.linear(Offset(yc, 0), Offset(yc, 2.6), const [Color(0xFF1C2230), Color(0xFF07090F)]),
    );
    // Ein Stück Innenwand fängt noch Licht.
    c.drawPath(
      Path()
        ..moveTo(yc - 1.44, 0)
        ..lineTo(yc - 1.44, 1.2)
        ..quadraticBezierTo(yc - 1.4, 2.0, yc - 0.9, 2.32)
        ..quadraticBezierTo(yc - 1.22, 1.7, yc - 1.2, 0)
        ..close(),
      Paint()..color = const Color(0x55808CA6),
    );
    // Schlussstein.
    c.drawPath(Path()..addPolygon([Offset(yc - 0.14, 2.6), Offset(yc + 0.14, 2.6), Offset(yc + 0.2, 3.02), Offset(yc - 0.2, 3.02)], true), Paint()..color = shade(stein, 0.22));
    // Eiszapfen am Bogen.
    for (var i = 0; i < 9; i++) {
      final a = math.pi * (0.16 + 0.68 * i / 8);
      final p = Offset(yc, 1.2) + Offset(math.cos(a), math.sin(a)) * 1.44;
      final l = 0.14 + rng.nextDouble() * 0.34;
      c.drawPath(Path()..addPolygon([p.translate(-0.05, 0.02), p.translate(0.05, 0.02), p.translate(0, -l)], true), Paint()..color = const Color(0xBBD3E4F6));
    }
    c.restore();
    // Gesims mit dicker Schneehaube.
    pen.worldBox(x0, yc - breit - 0.12, x1 + 0.12, yc + breit + 0.12, hoch, hoch + 0.16, shade(stein, 0.1));
    pen.worldBox(x0 - 0.1, yc - breit - 0.14, x1 + 0.14, yc + breit + 0.14, hoch + 0.16, hoch + 0.42, _weiss, top: const Color(0xFFF4F8FD), eastC: const Color(0xFFAFC0DA), south: const Color(0xFFCBD8EA));
    pen.worldBox(x0, yc - breit - 1.34, x1 - 0.1, yc - breit, 2.1, 2.3, _weiss, eastC: const Color(0xFFAFC0DA));
    // Laterne neben dem Tunnelmund.
    final l = pen.w(x1 + 0.12, yc + 1.95, 1.9);
    c.drawLine(pen.w(x1, yc + 1.95, 2.1), pen.w(x1 + 0.16, yc + 1.95, 2.1), pen.stroke(const Color(0xFF1F2127), 1.6));
    c.drawCircle(l, 15, Paint()..shader = Gradient.radial(l, 15, const [Color(0x88FFD28A), Color(0x00FFD28A)]));
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: l, width: 6, height: 8.5), const Radius.circular(1.6)), Paint()..color = const Color(0xFF2A2C33));
    c.drawRect(Rect.fromCenter(center: l, width: 3.6, height: 5.6), Paint()..color = const Color(0xFFFFE9B4));
  }

  /// Laternen an den Tunneln: Ort und Höhe.
  Iterable<(double, double, double)> get laternen => [for (final yc in tunnel) (fussWest + 1.0, yc + 1.95, 1.9)];

  /// Telegrafenmast; die Drähte laufen in flachen Bögen zum nächsten Mast
  /// [weit] Kacheln weiter östlich.
  void telegrafenmast(IsoPen pen, double weit) {
    final c = pen.c;
    const holz = Color(0xFF4B3D33);
    c.drawLine(pen.p(0.5, 0.5, 0), pen.p(0.5, 0.5, 3.0), pen.stroke(shade(holz, -0.25), 4.2));
    c.drawLine(pen.p(0.48, 0.52, 0), pen.p(0.48, 0.52, 3.0), pen.stroke(shade(holz, 0.2), 1.3));
    for (final z in const [2.45, 2.8]) {
      c.drawLine(pen.p(0.5, 0.06, z), pen.p(0.5, 0.94, z), pen.stroke(holz, 3));
      c.drawLine(pen.p(0.48, 0.06, z + 0.05), pen.p(0.48, 0.94, z + 0.05), pen.stroke(const Color(0xDDE6EDF6), 1.7));
      for (final v in const [0.12, 0.88]) {
        final a = pen.p(0.5, v, z + 0.1);
        c.drawCircle(a, 1.7, Paint()..color = const Color(0xFFBFD0D6));
        if (weit <= 0) continue;
        final b = pen.p(0.5 + weit, v, z + 0.1);
        c.drawPath(
          Path()
            ..moveTo(a.dx, a.dy)
            ..quadraticBezierTo((a.dx + b.dx) / 2, (a.dy + b.dy) / 2 + 26, b.dx, b.dy),
          pen.stroke(const Color(0x8C9AA8BE), 0.9),
        );
      }
    }
    c.drawOval(Rect.fromCenter(center: pen.p(0.5, 0.55, 0.02), width: 22, height: 9), Paint()..color = const Color(0xFFDDE6F2));
  }

  /// Formsignal auf Halt: rot-weißer Flügel waagerecht, rotes Licht.
  void signal(IsoPen pen) {
    final c = pen.c;
    const eisen = Color(0xFF3A3F4A);
    for (final d in const [-1.7, 1.7]) {
      c.drawLine(pen.p(0.5, 0.5, 0).translate(d * 1.5, 0), pen.p(0.5, 0.5, 2.9).translate(d, 0), pen.stroke(eisen, 1.5));
    }
    for (var i = 0; i < 9; i++) {
      final a = pen.p(0.5, 0.5, i * 0.32), b = pen.p(0.5, 0.5, i * 0.32 + 0.32);
      c.drawLine(a.translate(i.isEven ? -2 : 2, 0), b.translate(i.isEven ? 2 : -2, 0), pen.stroke(eisen, 0.9));
    }
    final o = pen.p(0.5, 0.5, 2.75);
    final fluegel = Path()..addPolygon([o.translate(-3, -3.4), o.translate(27, 11.6), o.translate(27, 18.6), o.translate(-3, 3.6)], true);
    c.drawPath(fluegel, pen.fill(const Color(0xFFEFEBE4)));
    c.drawPath(fluegel, pen.stroke(const Color(0xFFC4342F), 1.8));
    c.drawCircle(o.translate(27, 15), 5.6, pen.fill(const Color(0xFFC4342F)));
    c.drawCircle(o.translate(27, 15), 3.2, pen.fill(const Color(0xFFEFEBE4)));
    final l = pen.p(0.5, 0.5, 2.2);
    c.drawCircle(l, 13, Paint()..shader = Gradient.radial(l, 13, const [Color(0xAAFF5A46), Color(0x00FF5A46)]));
    c.drawCircle(l, 2.6, pen.fill(const Color(0xFFFFB0A0)));
  }
}
