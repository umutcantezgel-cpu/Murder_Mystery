import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:mordakte_core/mordakte_core.dart' show Pt, Rng;

import '../iso_math.dart';
import 'iso_pen.dart';
import 'palette.dart';
import 'verteiler.dart';

/// Das Meer rund um das Motel (Kulisse `motel`): Strand, Brandung, ein Steg
/// mit Boot und die gesperrte Brücke zum Festland.
///
/// Alles bis auf [brandung] liegt im gebackenen Bild der Kulisse. Koordinaten
/// sind Kacheln; was über oder unter dem Boden liegt, rechnet [_g] um.
class Meer {
  Meer(this.w, this.h, this.reichweite, this.pal, this.deckkraft);

  /// Größe der Karte in Kacheln.
  final int w, h, reichweite;
  final ScenePalette pal;

  /// Deckkraft der Kulisse im Abstand d (Kacheln) von der Karte.
  final double Function(num d) deckkraft;

  static const _weiss = Color(0xFFFFFFFF);
  static const _schwarz = Color(0xFF000000);
  static const _flach = Color(0xFF3F9AA0), _tief = Color(0xFF16344F);

  /// Punkt in Höhe [z] über dem Boden, in Bodenkoordinaten.
  static Offset _g(double x, double y, double z) {
    final k = z * Iso.unitZ / (2 * Iso.halfH);
    return Offset(x - k, y - k);
  }

  double _ost(double y) => w + 4.6 + 0.55 * math.sin(y * 0.5 + 1.2) + 0.28 * math.sin(y * 1.27);
  double _sued(double x) => h + 7.7 + 0.42 * math.sin(x * 0.43) + 0.24 * math.sin(x * 1.1 + 2);

  /// Uferlinie von Nordosten um die Ecke nach Südwesten.
  late final List<Offset> ufer = () {
    final r = reichweite.toDouble();
    final a = Offset(_ost(h + 5.5), h + 5.5), b = Offset(w + 1.0, _sued(w + 1.0));
    final knick = Offset(a.dx + 0.1, b.dy + 0.2);
    return [
      for (var y = -r; y < h + 5.5; y += 0.5) Offset(_ost(y), y),
      for (var i = 0; i <= 8; i++) Offset.lerp(Offset.lerp(a, knick, i / 8), Offset.lerp(knick, b, i / 8), i / 8)!,
      for (var x = w + 0.5; x >= -r; x -= 0.5) Offset(x, _sued(x)),
    ];
  }();

  late final Path _wasser = () {
    final r = reichweite.toDouble();
    return Path()..addPolygon([...ufer, Offset(-r, h + r), Offset(w + r, h + r), Offset(w + r, -r)], true);
  }();

  /// Brücke: Fahrbahn samt beider Gehwege.
  late final Rect bruecke = Rect.fromLTRB(_ost(h + 3) - 0.8, h.toDouble(), (w + reichweite).toDouble(), h + 6.0);

  /// Mitte des Stegs, seine Länge beginnt am Strand.
  static const _stegY = 3.2;
  late final Rect steg = Rect.fromLTRB(_ost(_stegY) - 0.9, _stegY - 0.42, _ost(_stegY) + 5.6, _stegY + 0.42);

  /// Kleine Lampen am Anfang und auf halber Länge des Stegs.
  late final List<Offset> steglampen = [Offset(steg.left + 0.15, steg.top + 0.1), Offset(steg.left + 3.1, steg.top + 0.1)];

  (double, Offset) _naechster(Offset p) {
    var best = double.infinity;
    var i0 = 0;
    for (var i = 0; i < ufer.length; i++) {
      final d = (ufer[i] - p).distanceSquared;
      if (d < best) {
        best = d;
        i0 = i;
      }
    }
    final a = ufer[math.max(0, i0 - 1)], b = ufer[math.min(ufer.length - 1, i0 + 1)];
    return (math.sqrt(best), (b - a) / (b - a).distance);
  }

  /// Abstand zum Ufer in Kacheln, im Wasser positiv.
  double tiefe(double x, double y) {
    final p = Offset(x, y);
    final d = _naechster(p).$1;
    return _wasser.contains(p) ? d : -d;
  }

  double _abstand(Offset p) => math.max(math.max(p.dx - w, p.dy - h), math.max(-p.dx, -p.dy)) + 0.5;

  // --- Gebacken --------------------------------------------------------------

  /// Schaumsäume an der Uferlinie mit Breite und Deckkraft; die äußeren sind
  /// lückenhaft. Dazu einzelne Blasen.
  late final List<(Path, double, double)> _saum = () {
    final rng = Rng(0x6d656572);
    final liste = <(Path, double, double)>[];
    for (final (weit, breit, kraft, luecke) in const [(0.1, 0.42, 0.3, 0.0), (0.02, 0.17, 0.75, 0.02), (0.26, 0.09, 0.6, 0.12), (0.55, 0.06, 0.42, 0.22)]) {
      final weg = Path();
      var an = false;
      for (var i = 1; i < ufer.length; i++) {
        for (var k = 0; k < 3; k++) {
          final o = _vorUfer(i, k / 3, weit + 0.09 * math.sin(i * 1.7 + k * 0.57 + weit * 9) + (rng.nextDouble() - 0.5) * 0.06);
          an ? weg.lineTo(o.dx, o.dy) : weg.moveTo(o.dx, o.dy);
          an = !rng.chance(luecke);
        }
      }
      liste.add((weg, breit, kraft));
    }
    return liste;
  }();

  late final List<(Offset, double)> _blasen = () {
    final rng = Rng(0x626c6173);
    return [
      for (var i = 1; i < ufer.length; i++)
        for (var k = 0; k < 7; k++) (_vorUfer(i, rng.nextDouble(), rng.nextDouble() * rng.nextDouble() * 0.9), 0.018 + rng.nextDouble() * 0.035),
    ];
  }();

  /// Punkt [weit] Kacheln vor dem Uferstück [i] (Anteil [t]) im Wasser.
  Offset _vorUfer(int i, double t, double weit) {
    final a = ufer[i - 1], b = ufer[i], r = (b - a) / (b - a).distance;
    return Offset.lerp(a, b, t)! + Offset(r.dy, -r.dx) * weit;
  }

  /// Zeichnet Wasser, nassen Sand, Steg und Brücke auf den Kacheln [tiles];
  /// die Leinwand steht in Bodenkoordinaten.
  void male(Canvas c, List<Pt> tiles) {
    final nah = [for (final t in tiles) if (tiefe(t.x + 0.5, t.y + 0.5) > -2.6) t];
    if (nah.isEmpty) return;
    final felder = nah.toSet();
    final linie = Path()..addPolygon(ufer, false);
    Paint strich(Color f, double breite) => Paint()
      ..color = f
      ..style = PaintingStyle.stroke
      ..strokeWidth = breite
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    c.save();
    c.clipRect(bruecke, clipOp: ClipOp.difference);
    // Nasser Sand glänzt dunkel; davor eine Linie aus Tang und Muscheln.
    for (final (b, a) in const [(2.7, 0.12), (1.9, 0.16), (1.1, 0.2)]) {
      c.drawPath(linie, strich(withAlpha(const Color(0xFF2B2530), a), b));
    }
    c.save();
    c.clipPath(_wasser);
    _flaeche(c, nah);
    for (final t in nah) {
      _wellen(c, t);
    }
    c.restore();
    for (final (weg, breit, kraft) in _saum) {
      c.drawPath(weg, strich(withAlpha(const Color(0xFFEAF6F6), kraft), breit));
    }
    final blase = Paint()..color = const Color(0xA0EAF6F6);
    for (final (o, r) in _blasen) {
      if (felder.contains(Pt(o.dx.floor(), o.dy.floor()))) c.drawCircle(o, r, blase);
    }
    c.restore();
    _steg(c);
    _bruecke(c);
  }

  /// Wasserfarbe als Netz: türkis am Ufer, dunkel in der Tiefe.
  void _flaeche(Canvas c, List<Pt> alle) => Verteiler.inBloecken(c, alle, (tiles) {
    final pos = Float32List(tiles.length * 12);
    final farben = Int32List(tiles.length * 6);
    var k = 0, f = 0;
    int ecke(double x, double y) {
      final t = (tiefe(x, y) / 4.6).clamp(0.0, 1.0);
      final wolke = 0.06 * math.sin(x * 0.9 + y * 0.35) * math.sin(y * 0.7 - x * 0.2);
      return shade(mix(_flach, _tief, math.sqrt(t)), wolke).toARGB32();
    }

    for (final t in tiles) {
      final x0 = t.x.toDouble(), y0 = t.y.toDouble(), x1 = x0 + 1, y1 = y0 + 1;
      final a = ecke(x0, y0), b = ecke(x1, y0), d = ecke(x1, y1), e = ecke(x0, y1);
      for (final (x, y, col) in [(x0 - 0.02, y0 - 0.02, a), (x1 + 0.02, y0 - 0.02, b), (x1 + 0.02, y1 + 0.02, d), (x0 - 0.02, y0 - 0.02, a), (x1 + 0.02, y1 + 0.02, d), (x0 - 0.02, y1 + 0.02, e)]) {
        pos[k++] = x;
        pos[k++] = y;
        farben[f++] = col;
      }
    }
    final v = Vertices.raw(VertexMode.triangles, pos, colors: farben);
    c.drawVertices(v, BlendMode.dst, Paint());
    v.dispose();
  });

  /// Wellenkämme der Kachel [t], gleichlaufend mit dem Ufer.
  void _wellen(Canvas c, Pt t) {
    final rng = Rng((t.x * 73856093) ^ (t.y * 19349663) ^ 0x6d65);
    final m = Offset(t.x + 0.5, t.y + 0.5);
    final (weit, tang) = _naechster(m);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final quer = Offset(-tang.dy, tang.dx);
    void kamm(Offset o, double l, double bauch, Color f, double breite) {
      final a = o - tang * l, b = o + tang * l;
      final s = o + quer * bauch;
      c.drawPath(
        Path()
          ..moveTo(a.dx, a.dy)
          ..quadraticBezierTo(s.dx, s.dy, b.dx, b.dy),
        p
          ..color = f
          ..strokeWidth = breite,
      );
    }

    for (var i = 0; i < 5; i++) {
      final o = Offset(t.x + rng.nextDouble(), t.y + rng.nextDouble());
      final l = 0.16 + rng.nextDouble() * 0.42, bauch = 0.06 + rng.nextDouble() * 0.12;
      kamm(o - quer * 0.05, l, bauch, withAlpha(_schwarz, 0.16), 0.07);
      kamm(o, l, bauch, withAlpha(mix(_flach, _weiss, 0.35), 0.14 + rng.nextDouble() * 0.2), 0.03 + rng.nextDouble() * 0.02);
    }
    // Der Hurrikan ist unterwegs: Schaumkronen draußen.
    if (weit > 1.4 && rng.chance(0.3)) {
      final o = Offset(t.x + rng.nextDouble(), t.y + rng.nextDouble());
      final l = 0.2 + rng.nextDouble() * 0.3;
      kamm(o, l, 0.12, const Color(0xB8EAF6F6), 0.06);
      kamm(o + quer * 0.09, l * 0.6, 0.08, const Color(0x70EAF6F6), 0.05);
      for (var i = 0; i < 4; i++) {
        c.drawCircle(o + tang * ((rng.nextDouble() - 0.5) * l * 2) - quer * (rng.nextDouble() * 0.12), 0.02 + rng.nextDouble() * 0.02, Paint()..color = const Color(0x90EAF6F6));
      }
    }
  }

  void _steg(Canvas c) {
    const holz = Color(0xFF8A7B70);
    const hoch = 0.3;
    final s = steg;
    final p = Paint();
    // Schatten auf Sand und Wasser.
    c.drawRect(s.shift(const Offset(0.12, 0.3)), p..color = withAlpha(_schwarz, 0.3));
    void pfahl(double x, double y, double oben) {
      final unten = _g(x, y, -0.12), kopf = _g(x, y, oben);
      c.drawLine(unten, kopf, Paint()..color = shade(holz, -0.5)..strokeWidth = 0.17..strokeCap = StrokeCap.round);
      c.drawLine(unten - const Offset(0.03, -0.03), kopf - const Offset(0.03, -0.03), Paint()..color = shade(holz, -0.15)..strokeWidth = 0.05);
      c.drawOval(Rect.fromCenter(center: unten, width: 0.36, height: 0.3), Paint()..color = const Color(0x66EAF6F6)..style = PaintingStyle.stroke..strokeWidth = 0.035);
    }

    for (var x = s.left + 1.3; x < s.right; x += 1.5) {
      pfahl(x, s.top, hoch + 0.3);
    }
    _boot(c, Offset(s.left + 4.1, s.bottom + 0.72));
    final a = _g(s.left, s.top, hoch), b = _g(s.right, s.bottom, hoch);
    for (var x = s.left; x < s.right - 0.01; x += 0.2) {
      final k = Rng((x * 97).round() ^ 0x5374);
      c.drawRect(Rect.fromLTRB(x - s.left + a.dx, a.dy, x - s.left + a.dx + 0.18, b.dy), p..color = shade(holz, (k.nextDouble() - 0.6) * 0.3));
    }
    // Vordere Kante der Bohlen.
    final kante = Path()..addPolygon([_g(s.left, s.bottom, hoch), _g(s.right, s.bottom, hoch), _g(s.right, s.bottom, hoch - 0.12), _g(s.left, s.bottom, hoch - 0.12)], true);
    c.drawPath(kante, p..color = shade(holz, -0.45));
    for (var x = s.left + 1.3; x < s.right; x += 1.5) {
      pfahl(x, s.bottom, hoch + 0.34);
    }
    for (final l in steglampen) {
      final o = _g(l.dx, l.dy, 0.86);
      c.drawLine(_g(l.dx, l.dy, hoch), o, Paint()..color = const Color(0xFF3A3547)..strokeWidth = 0.07);
      c.drawCircle(o, 0.13, Paint()..color = const Color(0xFFFFD79A));
      c.drawCircle(o, 0.07, Paint()..color = const Color(0xFFFFF4DC));
    }
  }

  /// Kleines Motorboot mit Persenning, der Bug zeigt aufs Meer hinaus.
  void _boot(Canvas c, Offset m) {
    Path rumpf(double z, double k) {
      final o = _g(m.dx, m.dy, z);
      return Path()
        ..moveTo(o.dx - 1.05 * k, o.dy - 0.36 * k)
        ..lineTo(o.dx + 0.3 * k, o.dy - 0.42 * k)
        ..quadraticBezierTo(o.dx + 0.95 * k, o.dy - 0.34 * k, o.dx + 1.3 * k, o.dy)
        ..quadraticBezierTo(o.dx + 0.95 * k, o.dy + 0.34 * k, o.dx + 0.3 * k, o.dy + 0.42 * k)
        ..lineTo(o.dx - 1.05 * k, o.dy + 0.36 * k)
        ..close();
    }

    c.drawPath(rumpf(-0.06, 1.12), Paint()..color = withAlpha(_schwarz, 0.3));
    for (var i = 0; i <= 9; i++) {
      final z = i / 9 * 0.34;
      final f = i < 3 ? const Color(0xFF1E6F78) : mix(const Color(0xFF9FA7B0), const Color(0xFFE9E4DA), i / 9);
      c.drawPath(rumpf(z, 0.86 + 0.14 * i / 9), Paint()..color = f);
    }
    c.drawPath(rumpf(0.35, 0.86), Paint()..color = const Color(0xFF2A6C86));
    c.drawPath(rumpf(0.4, 0.62), Paint()..color = const Color(0xFF3A86A0));
    c.drawLine(_g(m.dx - 0.55, m.dy, 0.43), _g(m.dx + 0.65, m.dy, 0.43), Paint()..color = const Color(0x99BFE6EE)..strokeWidth = 0.04..strokeCap = StrokeCap.round);
    // Außenborder am Heck.
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: _g(m.dx - 1.12, m.dy, 0.3), width: 0.26, height: 0.3), const Radius.circular(0.08)), Paint()..color = const Color(0xFF23252B));
  }

  void _bruecke(Canvas c) {
    final x0 = _ost(h + 6.0) - 0.4, x1 = bruecke.right, y = bruecke.bottom;
    const beton = Color(0xFF77747E);
    Path wand(double a, double b, double oben, double unten, [double yy = 0]) =>
        Path()..addPolygon([_g(a, y + yy, oben), _g(b, y + yy, oben), _g(b, y + yy, unten), _g(a, y + yy, unten)], true);
    // Schatten der Brücke auf dem Wasser, Pfeiler mit Gischt.
    c.drawPath(wand(x0 + 0.4, x1, -0.3, -1.35), Paint()..color = withAlpha(_schwarz, 0.36));
    for (var x = x0 + 1.6; x < x1; x += 3.1) {
      c.drawPath(wand(x, x + 0.62, -0.3, -1.0), Paint()..color = shade(beton, -0.42));
      c.drawPath(wand(x, x + 0.2, -0.3, -1.0), Paint()..color = shade(beton, -0.2));
      final fuss = _g(x + 0.31, y, -1.0);
      c.drawOval(Rect.fromCenter(center: fuss, width: 1.0, height: 0.5), Paint()..color = const Color(0x8CEAF6F6)..style = PaintingStyle.stroke..strokeWidth = 0.06);
    }
    c.drawPath(wand(x0, x1, 0, -0.34), Paint()..color = shade(beton, -0.22));
    c.drawPath(wand(x0, x1, 0, -0.07), Paint()..color = shade(beton, 0.2));
    for (final (yy, kraft) in [(bruecke.top + 0.12, 0.7), (y - 0.1, 1.0)]) {
      final metall = mix(const Color(0xFF9FC9CC), pal.fog, 0.2);
      final holm = Paint()..strokeCap = StrokeCap.round;
      for (var x = bruecke.left + 0.5; x < x1; x += 0.75) {
        c.drawLine(_g(x, yy, 0), _g(x, yy, 0.52), holm..color = withAlpha(shade(metall, -0.35), kraft)..strokeWidth = 0.07);
      }
      for (final (z, b) in const [(0.28, 0.05), (0.52, 0.085)]) {
        c.drawLine(_g(bruecke.left + 0.4, yy, z), _g(x1, yy, z), holm..color = withAlpha(metall, kraft)..strokeWidth = b);
      }
    }
  }

  // --- Dinge am Strand -------------------------------------------------------

  /// Rot-weiße Schranke mit Warnlampe: Die Brücke ist gesperrt.
  void sperre(IsoPen pen) {
    final c = pen.c;
    for (final v in const [0.08, 0.92]) {
      c.drawLine(pen.p(0.35, v, 0), pen.p(0.5, v, 0.62), pen.stroke(const Color(0xFF55585F), 2));
      c.drawLine(pen.p(0.66, v, 0), pen.p(0.5, v, 0.62), pen.stroke(const Color(0xFF74777F), 2));
    }
    // Der Balken steht quer zur Fahrbahn: sichtbar ist seine Ostseite nicht,
    // also zeigt ihn eine schmale Schräge von oben.
    for (final (z0, z1) in const [(0.2, 0.34), (0.42, 0.6)]) {
      pen.box(0.46, 0, 0.54, 1, z0, z1, const Color(0xFFE8E4DC));
      pen.onSide(0.54, () {
        for (var i = 0; i < 5; i++) {
          final a = i * 0.2 + 0.02;
          c.drawPath(Path()..addPolygon([Offset(a, z0), Offset(a + 0.1, z0), Offset(a + 0.16, z1), Offset(a + 0.06, z1)], true), Paint()..color = const Color(0xFFD23A3A));
        }
      });
      for (var i = 0; i < 5; i++) {
        final a = i * 0.2 + 0.04;
        pen.topRect(0.46, a, 0.54, a + 0.1, z1, pen.fill(const Color(0xFFE04848)));
      }
    }
    final l = pen.p(0.5, 0.5, 0.72);
    c.drawCircle(l, 7, Paint()..shader = Gradient.radial(l, 7, const [Color(0x99FFB04A), Color(0x00FFB04A)]));
    c.drawCircle(l, 2.6, Paint()..color = const Color(0xFFFFB347));
    c.drawCircle(l - const Offset(0.7, 0.8), 1, Paint()..color = const Color(0xFFFFF0CF));
  }

  /// Rettungsturm der Strandwache in Pastell, die Läden sind geschlossen.
  void rettungsturm(IsoPen pen) {
    final c = pen.c;
    const holz = Color(0xFFC9BBAA), rosa = Color(0xFFE79BB4), tuerkis = Color(0xFF58B7B4);
    pen.oval(0.55, 0.6, 0, 0.62, pen.fill(withAlpha(_schwarz, 0.25)));
    for (final (u, v) in const [(0.02, 0.1), (0.98, 0.1), (0.02, 0.98), (0.98, 0.98)]) {
      c.drawLine(pen.p(u, v, 0), pen.p(u, v, 0.62), pen.stroke(shade(holz, -0.35), 3));
    }
    c.drawLine(pen.p(0.02, 0.98, 0.05), pen.p(0.98, 0.98, 0.58), pen.stroke(shade(holz, -0.2), 1.6));
    c.drawLine(pen.p(0.98, 0.98, 0.05), pen.p(0.98, 0.1, 0.58), pen.stroke(shade(holz, -0.42), 1.6));
    pen.box(-0.06, 0, 1.06, 1.06, 0.6, 0.68, holz);
    pen.box(0.08, 0.06, 0.92, 0.72, 0.68, 1.34, rosa);
    pen.onFront(0.72, () {
      for (var i = 1; i < 6; i++) {
        c.drawLine(Offset(0.08, 0.68 + i * 0.11), Offset(0.92, 0.68 + i * 0.11), Paint()..color = withAlpha(shade(rosa, -0.4), 0.4)..strokeWidth = 0.012);
      }
      c.drawRect(const Rect.fromLTRB(0.2, 0.86, 0.8, 1.2), Paint()..color = tuerkis);
      for (var i = 0; i < 4; i++) {
        c.drawRect(Rect.fromLTRB(0.22, 0.88 + i * 0.08, 0.78, 0.92 + i * 0.08), Paint()..color = shade(tuerkis, -0.25));
      }
    });
    pen.onSide(0.92, () {
      c.drawRect(const Rect.fromLTRB(0.24, 0.68, 0.54, 1.2), Paint()..color = shade(tuerkis, -0.35));
    });
    final lampe = pen.p(0.98, 0.9, 1.26);
    c.drawCircle(lampe, 6, Paint()..shader = Gradient.radial(lampe, 6, const [Color(0x88FFD79A), Color(0x00FFD79A)]));
    c.drawCircle(lampe, 1.8, Paint()..color = const Color(0xFFFFF0CF));
    // Geländer der Veranda und Flachdach mit Überstand.
    for (final (a, b) in const [((-0.04, 1.04), (1.04, 1.04)), ((1.04, 1.04), (1.04, 0.02))]) {
      c.drawLine(pen.p(a.$1, a.$2, 0.98), pen.p(b.$1, b.$2, 0.98), pen.stroke(const Color(0xFFF0EAE0), 1.8));
      for (var i = 0; i <= 4; i++) {
        final u = a.$1 + (b.$1 - a.$1) * i / 4, v = a.$2 + (b.$2 - a.$2) * i / 4;
        c.drawLine(pen.p(u, v, 0.68), pen.p(u, v, 0.98), pen.stroke(const Color(0xFFE0D8CC), 1.3));
      }
    }
    pen.box(-0.04, -0.04, 1.04, 0.96, 1.34, 1.42, tuerkis, top: shade(tuerkis, 0.1));
  }

  /// Drei Surfbretter stecken im Sand.
  void surfbretter(IsoPen pen) {
    final c = pen.c;
    pen.oval(0.5, 0.6, 0, 0.5, pen.fill(withAlpha(_schwarz, 0.22)));
    for (final (u, f, s) in const [(0.1, Color(0xFFE8B84A), Color(0xFFB5472F)), (0.5, Color(0xFFE9E2D4), Color(0xFF2F8F96)), (0.9, Color(0xFFE17A9C), Color(0xFFF6EBDD))]) {
      final fuss = pen.p(u, 0.5, 0), kopf = pen.p(u - 0.06, 0.4, 1.06);
      final r = kopf - fuss, q = Offset(-r.dy, r.dx) / r.distance * 4.6;
      Path brett(double k) => Path()
        ..moveTo(fuss.dx - q.dx * 0.6 * k, fuss.dy - q.dy * 0.6 * k)
        ..cubicTo(fuss.dx + r.dx * 0.4 - q.dx * 1.3 * k, fuss.dy + r.dy * 0.4 - q.dy * 1.3 * k, fuss.dx + r.dx * 0.85 - q.dx * k, fuss.dy + r.dy * 0.85 - q.dy * k, kopf.dx, kopf.dy)
        ..cubicTo(fuss.dx + r.dx * 0.85 + q.dx * k, fuss.dy + r.dy * 0.85 + q.dy * k, fuss.dx + r.dx * 0.4 + q.dx * 1.3 * k, fuss.dy + r.dy * 0.4 + q.dy * 1.3 * k, fuss.dx + q.dx * 0.6 * k, fuss.dy + q.dy * 0.6 * k)
        ..close();
      c.drawPath(brett(1).shift(const Offset(1.4, 0.5)), pen.fill(shade(f, -0.45)));
      c.drawPath(brett(1), pen.fill(f));
      c.save();
      c.clipPath(brett(1));
      c.drawLine(fuss, kopf, pen.stroke(s, 1.6));
      final m = fuss + r * 0.62;
      c.drawLine(m - q * 1.5, m + q * 1.5 + const Offset(0, 1.5), pen.stroke(s, 3));
      c.restore();
    }
  }

  /// Zugeklappter Sonnenschirm neben einer umgedrehten Liege.
  void sonnenschirm(IsoPen pen) {
    final c = pen.c;
    pen.oval(0.5, 0.55, 0, 0.34, pen.fill(withAlpha(_schwarz, 0.22)));
    c.drawLine(pen.p(0.5, 0.5, 0), pen.p(0.5, 0.5, 1.12), pen.stroke(const Color(0xFFD9D3C6), 1.8));
    final o = pen.p(0.5, 0.5, 1.08), u = pen.p(0.5, 0.5, 0.42);
    for (final (a, b, f) in const [(-5.0, -1.4, Color(0xFF2F9A9A)), (-1.6, 1.8, Color(0xFFF1ECE2)), (1.6, 5.0, Color(0xFF237A7E))]) {
      c.drawPath(
        Path()
          ..moveTo(o.dx, o.dy)
          ..quadraticBezierTo(u.dx + a * 1.2, (o.dy + u.dy) / 2, u.dx + a, u.dy)
          ..lineTo(u.dx + b, u.dy + 1)
          ..quadraticBezierTo(u.dx + b * 1.2, (o.dy + u.dy) / 2, o.dx, o.dy)
          ..close(),
        pen.fill(f),
      );
    }
    c.drawLine(Offset(u.dx - 4.4, u.dy - 7), Offset(u.dx + 4.4, u.dy - 6), pen.stroke(const Color(0xFFB5472F), 1.4));
  }

  // --- Bewegt ----------------------------------------------------------------

  /// Stücke der Uferlinie für die Brandung, mit Richtung aufs Meer hinaus.
  late final List<({List<Offset> punkte, List<Offset> aussen, double kraft, double phase, Rect feld})> _stuecke = () {
    final liste = <({List<Offset> punkte, List<Offset> aussen, double kraft, double phase, Rect feld})>[];
    const n = 5;
    for (var i = 0; i + n < ufer.length; i += n - 1) {
      final p = ufer.sublist(i, i + n);
      if (p.any((o) => bruecke.inflate(0.6).contains(o) || (o.dy - _stegY).abs() < 0.9 && o.dx > w)) continue;
      final kraft = deckkraft(_abstand(p[n ~/ 2]));
      if (kraft < 0.12) continue;
      final welt = [for (final o in p) Iso.toScreen(o.dx, o.dy)];
      var feld = Rect.fromPoints(welt.first, welt.last);
      for (final o in welt) {
        feld = feld.expandToInclude(Rect.fromCenter(center: o, width: 1, height: 1));
      }
      liste.add((
        punkte: p,
        aussen: [
          for (var k = 0; k < n; k++)
            () {
              final a = ufer[math.max(0, i + k - 1)], b = ufer[math.min(ufer.length - 1, i + k + 1)];
              final t = (b - a) / (b - a).distance;
              return Offset(t.dy, -t.dx);
            }(),
        ],
        kraft: kraft,
        phase: 0.35 * math.sin(i * 0.31) + 0.2 * math.sin(i * 0.83 + 1),
        feld: feld.inflate(70),
      ));
    }
    return liste;
  }();

  late final List<(Offset, double, double)> _glitzer = () {
    final rng = Rng(0x676c69);
    final liste = <(Offset, double, double)>[];
    for (var i = 0; i < 900 && liste.length < 120; i++) {
      final p = Offset(rng.nextDouble() * (w + 2 * reichweite) - reichweite, rng.nextDouble() * (h + 2 * reichweite) - reichweite);
      final k = deckkraft(_abstand(p));
      if (k < 0.15 || bruecke.inflate(1.4).contains(p) || steg.inflate(1.4).contains(p) || tiefe(p.dx, p.dy) < 0.8) continue;
      liste.add((Iso.toScreen(p.dx, p.dy), k, rng.nextDouble() * 6.28));
    }
    return liste;
  }();

  /// Wellen laufen auf den Strand zu und vergehen, draußen glitzert es. Nur
  /// helle Striche nach dem Licht: Das Bild darunter bleibt stehen.
  void brandung(Canvas c, Rect cull, double t) {
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final s in _stuecke) {
      if (!s.feld.overlaps(cull)) continue;
      for (var k = 0; k < 3; k++) {
        final lauf = (t / 6.5 + k / 3 + s.phase) % 1.0;
        final weit = 2.1 * (1 - lauf) * (1 - lauf * 0.25) - 0.12;
        final a = math.sin(math.pi * math.pow(lauf, 1.4)) * s.kraft * 0.42;
        if (a < 0.02) continue;
        final weg = Path();
        for (var i = 0; i < s.punkte.length; i++) {
          final o = s.punkte[i] + s.aussen[i] * (weit + 0.1 * math.sin(s.punkte[i].dx * 1.9 + s.punkte[i].dy * 2.3 + k * 2));
          final q = Iso.toScreen(o.dx, o.dy);
          i == 0 ? weg.moveTo(q.dx, q.dy) : weg.lineTo(q.dx, q.dy);
        }
        c.drawPath(weg, p..color = Color.fromRGBO(214, 240, 242, a)..strokeWidth = 0.9 + 1.5 * lauf);
      }
    }
    final g = Paint();
    for (final (o, k, ph) in _glitzer) {
      if (!cull.contains(o)) continue;
      final a = math.sin(t * 1.3 + ph);
      if (a < 0.5) continue;
      c.drawOval(Rect.fromCenter(center: o, width: 7, height: 1.4), g..color = Color.fromRGBO(200, 236, 244, (a - 0.5) * k * 0.9));
    }
  }
}
