import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../spiegellicht_spiel.dart';
import 'fundstuecke.dart';
import '../statuen_spiel.dart' show Regung;
import 'statuensaal.dart';
import 'stift.dart';

/// Wo im Bild welche Kachel liegt. Auf hohen Schirmen liegt der Saal gekippt: Aus Reihen werden Spalten.
class Saalplan {
  const Saalplan({required this.kipp, required this.b, required this.t, required this.w, required this.h, required this.o});

  final bool kipp;

  /// Spalten und Reihen, wie man sie sieht.
  final int b, t;

  /// So groß ist eine Kachel, und wo die Mitte der ersten liegt.
  final double w, h;
  final Offset o;

  Offset ort(double x, double y) => kipp ? o + Offset(y * w, x * h) : o + Offset(x * w, y * h);

  /// Eine Lage im Spiel, wie sie im Bild steht. Beim Kippen tauschen liegend und stehend.
  int lage(int l) => kipp ? (6 - l) % 4 : l;

  /// Wie hoch über dem Boden das Licht läuft.
  double get hoch => 0.52 * w;
}

/// Der Spiegelgang um Mitternacht: Alle Kerzen sind aus, eine einzige brennt noch.
abstract final class Spiegelsaal {
  static const _gold = Color(0xFFC79B45), _nacht = Color(0xFF3A3550), warm = Color(0xFFFFD79A);

  static void raum(Canvas c, Size g, SpiegellichtSpiel s, Saalplan p) {
    final st = Stift(c, 1764), w = p.w, h = p.h, links = p.o.dx - w / 2, oben = p.o.dy - h / 2, rechts = links + p.b * w, unten = oben + p.t * h;
    c.drawRect(Offset.zero & g, Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(0, g.height), const [Color(0xFF17141F), Color(0xFF0D0B13)]));
    final innen = Rect.fromLTRB(links + w, oben + h, rechts - w, unten - h);
    // Der Boden: Rauten aus zwei Hölzern, vom Mond blau.
    c
      ..save()
      ..clipRect(innen)
      ..drawRect(innen, Paint()..shader = ui.Gradient.linear(innen.topLeft, innen.bottomRight, const [Color(0xFF4A4256), Color(0xFF2C2738)]));
    for (var y = 0; y < p.t * 2; y++) {
      for (var x = 0; x < p.b * 2; x++) {
        final m = Offset(links + x * w / 2, oben + y * h / 2);
        if ((x + y).isEven) c.drawPath(vieleck([m + Offset(0, -h / 2), m + Offset(w / 2, 0), m + Offset(0, h / 2), m + Offset(-w / 2, 0)]), Paint()..color = Color.fromRGBO(214, 190, 220, x % 4 == 0 ? 0.075 : 0.045));
      }
    }
    for (var y = 0; y <= p.t; y++) {
      for (var x = 0; x <= p.b; x++) {
        final m = Offset(links + x * w, oben + y * h);
        c.drawPath(vieleck([m + Offset(0, -h * 0.09), m + Offset(w * 0.09, 0), m + Offset(0, h * 0.09), m + Offset(-w * 0.09, 0)]), Paint()..color = const Color(0x55C9A25A));
      }
    }
    // Mondlicht durch ein hohes Fenster.
    c.drawPath(
      vieleck([Offset(innen.left + innen.width * 0.56, innen.top), Offset(innen.left + innen.width * 0.72, innen.top), Offset(innen.left + innen.width * 0.52, innen.bottom), Offset(innen.left + innen.width * 0.26, innen.bottom)]),
      Paint()..color = const Color(0x1C9FB4E8)..maskFilter = MaskFilter.blur(BlurStyle.normal, w * 0.12),
    );
    c.restore();
    // Die Wände: hinten hoch, an den Seiten schmal.
    final hinten = Rect.fromLTRB(links, oben - 0.55 * w, rechts, oben + h);
    c.drawRect(hinten, Paint()..shader = ui.Gradient.linear(hinten.topLeft, hinten.bottomLeft, [ton(_nacht, -0.35), _nacht]));
    for (var x = 0; x < p.b; x++) {
      final f = Rect.fromLTRB(links + x * w + 0.09 * w, hinten.top + 0.2 * w, links + (x + 1) * w - 0.09 * w, hinten.bottom - 0.26 * h);
      st.linie(Path()..addRect(f), const Color(0x55C9A25A), 0.028 * w);
    }
    st
      ..koerper(Path()..addRect(Rect.fromLTRB(links, hinten.top - 0.1 * w, rechts, hinten.top + 0.08 * w)), ton(_gold, -0.45), h: 0.05 * w, kante: 0.02 * w)
      ..koerper(Path()..addRect(Rect.fromLTRB(links, hinten.bottom - 0.17 * h, rechts, hinten.bottom)), ton(_gold, -0.6), h: 0.1 * w, kante: 0.02 * w);
    for (final r in [Rect.fromLTRB(links, hinten.bottom - 0.17 * h, links + w, unten), Rect.fromLTRB(rechts - w, hinten.bottom - 0.17 * h, rechts, unten), Rect.fromLTRB(links, unten - h, rechts, unten)]) {
      c.drawRect(r, Paint()..color = ton(_nacht, -0.42));
    }
    final rand = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Rect.fromLTRB(innen.left - 0.14 * w, innen.top, innen.right + 0.14 * w, innen.bottom + 0.14 * w))
      ..addRect(innen);
    st.koerper(rand, ton(_gold, -0.55), h: 0.05 * w, kante: 0.02 * w);
    // Schatten der Rückwand auf dem Boden.
    c.drawRect(Rect.fromLTRB(innen.left, innen.top, innen.right, innen.top + 0.5 * h), Paint()..shader = ui.Gradient.linear(innen.topLeft, innen.topLeft + Offset(0, 0.5 * h), const [Color(0x66000000), Color(0x00000000)]));
    for (final (y, z) in s.karte.indexed) {
      for (var x = 0; x < z.length; x++) {
        if (z[x] == '#' && x > 0 && y > 0 && x < z.length - 1 && y < s.tief - 1) saeule(st, p.ort(x.toDouble(), y.toDouble()), w, h);
      }
    }
  }

  static void saeule(Stift s, Offset m, double w, double h) {
    s.c.drawOval(Rect.fromCenter(center: m + Offset(w * 0.1, h * 0.12), width: w * 0.95, height: h * 0.8), Paint()..color = const Color(0x77000000)..maskFilter = MaskFilter.blur(BlurStyle.normal, w * 0.06));
    const stein = Color(0xFF8C8398);
    s.koerper(Path()..addRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: m + Offset(0, h * 0.14), width: w * 0.84, height: h * 0.5), Radius.circular(w * 0.06))), ton(stein, -0.3), h: 0, kante: 0.02 * w);
    final schaft = Rect.fromLTRB(m.dx - w * 0.29, m.dy - w * 0.98, m.dx + w * 0.29, m.dy + h * 0.2);
    s.c.drawRRect(
      RRect.fromRectAndCorners(schaft, bottomLeft: Radius.elliptical(w * 0.29, h * 0.14), bottomRight: Radius.elliptical(w * 0.29, h * 0.14)),
      Paint()..shader = ui.Gradient.linear(schaft.centerLeft, schaft.centerRight, [ton(stein, -0.25), ton(stein, 0.18), ton(stein, -0.2), ton(stein, -0.62)], const [0, 0.28, 0.6, 1]),
    );
    for (var i = -2; i <= 2; i++) {
      s.strich(Offset(m.dx + i * w * 0.1, schaft.top + w * 0.08), Offset(m.dx + i * w * 0.1, schaft.bottom - h * 0.06), const Color(0x33000000), w * 0.025);
    }
    s
      ..koerper(eckPfad(Offset(m.dx, schaft.top), w * 0.82, w * 0.2, w * 0.05), ton(stein, 0.02), h: 0, kante: 0.02 * w)
      ..koerper(eckPfad(Offset(m.dx, schaft.top - w * 0.13), w * 0.7, w * 0.1, w * 0.03), ton(_gold, -0.35), h: 0, kante: 0.02 * w);
  }

  /// Ein Stehspiegel auf seinem Drehfuß. [w0] ist sein Winkel im Bild (null liegt quer), [an] wie hell das Licht darauf fällt.
  static void stehspiegel(Canvas c, Offset m, double w, double h, double w0, {double an = 0, double glimmt = 0, bool fest = false, bool gewaehlt = false}) {
    final s = Stift(c, 5), fuss = Rect.fromCenter(center: m, width: w * 0.82, height: h * 0.76);
    c.drawOval(fuss.shift(Offset(w * 0.05, h * 0.07)), Paint()..color = const Color(0x88000000)..maskFilter = MaskFilter.blur(BlurStyle.normal, w * 0.04));
    final metall = fest ? const Color(0xFF5C6070) : const Color(0xFFA8823C);
    s.metall(Path()..addOval(fuss), ton(metall, -0.3 + an * 0.3), h: 0, kante: w * 0.02);
    c.drawOval(fuss.deflate(w * 0.09), Paint()..color = Color.fromRGBO(20, 16, 26, 0.55 - an * 0.25));
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4, r = Offset(math.cos(a) * fuss.width / 2, math.sin(a) * fuss.height / 2);
      s.strich(m + r * 0.8, m + r * 0.95, ton(metall, 0.35), w * 0.03);
    }
    if (glimmt > 0 || gewaehlt) {
      c.drawOval(
        fuss.inflate(w * 0.06),
        Paint()..style = PaintingStyle.stroke..strokeWidth = w * 0.06..color = Color.fromRGBO(255, 224, 150, gewaehlt ? 0.95 : glimmt),
      );
    }
    final e = Offset(math.cos(w0) * w * 0.41, -math.sin(w0) * h * 0.41), n = Offset(math.sin(w0) * w * 0.055, math.cos(w0) * h * 0.055), a = m - e, z = m + e;
    // Zwei Arme halten den Rahmen.
    s
      ..strich(a, a - Offset(0, w * 0.2), ton(metall, -0.2), w * 0.07)
      ..strich(z, z - Offset(0, w * 0.2), ton(metall, -0.2), w * 0.07)
      ..strich(a, z, ton(metall, -0.1), w * 0.06);
    Path scheibe(Offset um, double rand) {
      const zahl = 14;
      return vieleck([
        for (var i = 0; i <= zahl; i++)
          () {
            final f = i / zahl, x = rand + (1 - 2 * rand) * f, bogen = math.pow(math.sin(math.pi * f), 0.6);
            return Offset.lerp(a, z, x)! + um - Offset(0, w * (0.66 + 0.3 * bogen) - rand * w * 0.8);
          }(),
        Offset.lerp(a, z, 1 - rand)! + um - Offset(0, w * 0.17 + rand * w * 0.6),
        Offset.lerp(a, z, rand)! + um - Offset(0, w * 0.17 + rand * w * 0.6),
      ]);
    }

    final vorn = n.dy >= 0 ? n : -n;
    s
      ..koerper(scheibe(-vorn, 0), ton(metall, -0.55), h: 0, kante: w * 0.02)
      ..koerper(vieleck([a - vorn - Offset(0, w * 0.17), a + vorn - Offset(0, w * 0.17), a + vorn - Offset(0, w * 0.66), a - vorn - Offset(0, w * 0.66)]), ton(metall, -0.4), h: 0, kante: 0)
      ..koerper(vieleck([z - vorn - Offset(0, w * 0.17), z + vorn - Offset(0, w * 0.17), z + vorn - Offset(0, w * 0.66), z - vorn - Offset(0, w * 0.66)]), ton(metall, -0.4), h: 0, kante: 0)
      ..metall(scheibe(vorn, 0), ton(metall, -0.05 + an * 0.25), h: 0, kante: w * 0.025);
    final glas = scheibe(vorn, 0.1), r = glas.getBounds();
    if (r.width > w * 0.03) {
      c.drawPath(
        glas,
        Paint()..shader = ui.Gradient.linear(r.topLeft, r.bottomRight, [misch(const Color(0xFF8D9AC0), const Color(0xFFFFF1CF), an), misch(const Color(0xFF39405C), const Color(0xFFFFCF82), an), misch(const Color(0xFF596485), const Color(0xFFFFE6B4), an)], const [0, 0.55, 1]),
      );
      c
        ..save()
        ..clipPath(glas);
      s
        ..strich(r.bottomLeft + Offset(r.width * 0.2, 0), r.topLeft + Offset(r.width * 0.62, 0), const Color(0x55FFFFFF), w * 0.07)
        ..strich(r.bottomLeft + Offset(r.width * 0.46, 0), r.topLeft + Offset(r.width * 0.88, 0), const Color(0x33FFFFFF), w * 0.03);
      c.restore();
    }
    if (fest) {
      for (final q in [a, z]) {
        s.metall(kreisPfad(q + vorn - Offset(0, w * 0.1), w * 0.075), const Color(0xFFB4BAC8), h: 0, kante: w * 0.015);
        s.strich(q + vorn - Offset(w * 0.04, w * 0.1), q + vorn - Offset(-w * 0.04, w * 0.1), const Color(0xFF2A2C36), w * 0.025);
      }
    }
  }

  /// Die Kerze vor ihrem Hohlspiegel. [r] ist die Richtung im Bild.
  static void kerze(Canvas c, Offset m, double w, double h, Offset r, double t) {
    final s = Stift(c, 9), flackern = math.sin(t * 9) * 0.03 + math.sin(t * 23) * 0.015, licht = m - Offset(0, w * 0.52);
    c.drawOval(Rect.fromCenter(center: m + Offset(w * 0.05, h * 0.06), width: w * 0.7, height: h * 0.5), Paint()..color = const Color(0x88000000)..maskFilter = MaskFilter.blur(BlurStyle.normal, w * 0.04));
    void schirm() {
      // Das Blech steht hinter der Flamme.
      final o = licht - Offset(r.dx * w * 0.26, r.dy * h * 0.2), b = r.dx.abs() > 0.5 ? w * 0.3 : w * 0.66;
      s
        ..strich(m - Offset(r.dx * w * 0.2, r.dy * h * 0.2), o, const Color(0xFF8A6A30), w * 0.06)
        ..metall(ovalPfad(o, b, w * 0.72), const Color(0xFFE2B75C), h: 0, kante: w * 0.025);
      c.drawOval(Rect.fromCenter(center: o, width: b * 0.74, height: w * 0.52), Paint()..shader = ui.Gradient.radial(o, w * 0.32, const [Color(0xFFFFF4D2), Color(0xFFF0B95A)]));
    }

    if (r.dy <= 0.5) schirm();
    s
      ..metall(ovalPfad(m, w * 0.6, h * 0.42), const Color(0xFFC79A3F), h: 0, kante: w * 0.02)
      ..metall(eckPfad(m - Offset(0, w * 0.1), w * 0.2, w * 0.16, w * 0.03), const Color(0xFFC79A3F), h: 0, kante: w * 0.02)
      ..koerper(eckPfad(m - Offset(0, w * 0.28), w * 0.15, w * 0.26, w * 0.02), const Color(0xFFF2E6C8), h: 0, kante: w * 0.015);
    c.drawPath(
      Path()
        ..moveTo(licht.dx, licht.dy - w * (0.17 + flackern))
        ..quadraticBezierTo(licht.dx + w * 0.11, licht.dy + w * 0.02, licht.dx, licht.dy + w * 0.1)
        ..quadraticBezierTo(licht.dx - w * 0.11, licht.dy + w * 0.02, licht.dx, licht.dy - w * (0.17 + flackern))
        ..close(),
      Paint()..color = const Color(0xFFFFE9A8),
    );
    if (r.dy > 0.5) schirm();
    final schein = w * (2.1 + flackern * 4);
    c.drawCircle(licht, schein, Paint()..blendMode = BlendMode.plus..shader = ui.Gradient.radial(licht, schein, const [Color(0x88FFB65C), Color(0x33FF9A3C), Color(0x00FF9A3C)], const [0, 0.35, 1]));
  }

  /// Das Licht selbst: Kern, Schein und ein Streifen auf dem Boden. [weit] ist, wie viele Kacheln weit es schon ist.
  static void strahl(Canvas c, SpiegellichtSpiel s, Saalplan p, double t) {
    final kern = Path(), boden = Path(), hub = Offset(0, -p.hoch), knie = <Offset>[];
    var rest = s.laenge;
    Offset? ende;
    for (final (i, x) in s.weg.indexed) {
      final lang = (x.x2 - x.x1).abs() + (x.y2 - x.y1).abs(), f = lang < 0.001 ? 0.0 : (rest / lang).clamp(0.0, 1.0);
      if (rest <= 0) break;
      final a = p.ort(x.x1, x.y1), b = Offset.lerp(a, p.ort(x.x2, x.y2), f)!;
      if (i == 0) {
        kern.moveTo(a.dx, a.dy - p.hoch);
        boden.moveTo(a.dx, a.dy);
      } else {
        knie.add(a + hub);
      }
      kern.lineTo(b.dx, b.dy - p.hoch);
      boden.lineTo(b.dx, b.dy);
      ende = b;
      rest -= lang;
    }
    if (ende == null) return;
    final puls = 1 + math.sin(t * 9) * 0.05 + math.sin(t * 23) * 0.03;
    void zug(Path q, double breit, Color f) => c.drawPath(
      q,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = breit * p.w
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.butt
        ..blendMode = BlendMode.plus
        ..color = f,
    );
    zug(boden, 0.62, const Color(0x14FFB050));
    zug(boden, 0.36, const Color(0x1CFFB050));
    zug(kern, 0.46 * puls, const Color(0x18FFBE66));
    zug(kern, 0.28 * puls, const Color(0x30FFC878));
    zug(kern, 0.13, const Color(0x88FFD890));
    zug(kern, 0.05, const Color(0xFFFFF3D0));
    for (final o in [...knie, ende + hub]) {
      c.drawCircle(o, p.w * 0.62, Paint()..blendMode = BlendMode.plus..shader = ui.Gradient.radial(o, p.w * 0.62, const [Color(0xAAFFE2A6), Color(0x44FFBC62), Color(0x00FFB050)], const [0, 0.3, 1]));
    }
    // Puderzucker und Staub im Licht.
    final z = math.Random(12);
    var ab = 0.0;
    for (final x in s.weg) {
      final lang = (x.x2 - x.x1).abs() + (x.y2 - x.y1).abs(), a = p.ort(x.x1, x.y1), b = p.ort(x.x2, x.y2);
      for (var i = 0; i < lang * 4; i++) {
        final u = z.nextDouble(), v = z.nextDouble(), tempo = 0.1 + z.nextDouble() * 0.3, quer = math.sin(t * tempo * 2 + v * 40) * 0.17, laengs = (u + t * tempo * 0.03) % 1;
        if (ab + laengs * lang > s.laenge) continue;
        final d = b - a, l = math.max(0.01, d.distance), o = Offset.lerp(a, b, laengs)! + Offset(-d.dy, d.dx) / l * quer * p.w + hub;
        c.drawCircle(o, p.w * (0.012 + v * 0.02), Paint()..color = Color.fromRGBO(255, 240, 208, 0.35 + 0.5 * math.sin(t * (1 + v) + u * 30).abs()));
      }
      ab += lang;
    }
  }

  /// Ein Wandspiegel im goldenen Rahmen, [r] ist sein Glas. [an] ist das Licht darin, [bild] was man sieht.
  static void wandspiegel(Canvas c, Rect r, double an, {ui.Image? bild, double da = 1, bool neu = false}) {
    final s = Stift(c, 31), w = r.width, rr = RRect.fromRectAndCorners(r, topLeft: Radius.elliptical(w / 2, w * 0.42), topRight: Radius.elliptical(w / 2, w * 0.42), bottomLeft: Radius.circular(w * 0.06), bottomRight: Radius.circular(w * 0.06));
    final aussen = rr.inflate(w * 0.1);
    s.schatten(Path()..addRRect(aussen), h: w * 0.05, staerke: 0.6);
    c
      ..drawRRect(rr, Paint()..shader = ui.Gradient.linear(r.topLeft, r.bottomRight, [misch(const Color(0xFF2C2F46), const Color(0xFF7A5128), an), misch(const Color(0xFF171826), const Color(0xFF3A2416), an)]))
      ..save()
      ..clipRRect(rr);
    if (an > 0) c.drawRect(r, Paint()..blendMode = BlendMode.plus..shader = ui.Gradient.radial(r.center - Offset(0, r.height * 0.1), r.height * 0.62, [Color.fromRGBO(255, 190, 110, 0.55 * an), const Color(0x00FFAA50)]));
    if (bild != null && da > 0) {
      final q = Rect.fromLTWH(0, 0, bild.width.toDouble(), bild.height.toDouble());
      c.drawImageRect(
        bild,
        q,
        r,
        Paint()
          ..filterQuality = FilterQuality.medium
          ..color = Color.fromRGBO(0, 0, 0, da)
          ..colorFilter = ui.ColorFilter.matrix([for (var i = 0; i < 3; i++) for (var j = 0; j < 5; j++) j == i ? ui.lerpDouble(const [0.3, 0.33, 0.48][i], const [1.02, 0.97, 0.88][i], an)! : 0.0, 0, 0, 0, 1, 0]),
      );
    }
    s
      ..strich(Offset(r.left + w * 0.08, r.bottom - r.height * 0.14), Offset(r.left + w * 0.5, r.top + r.height * 0.06), Color.fromRGBO(255, 255, 255, 0.08 + 0.05 * an), w * 0.09)
      ..strich(Offset(r.left + w * 0.3, r.bottom - r.height * 0.06), Offset(r.left + w * 0.74, r.top + r.height * 0.1), Color.fromRGBO(255, 255, 255, 0.05 + 0.04 * an), w * 0.04);
    c.restore();
    final rahmen = Path()
      ..fillType = PathFillType.evenOdd
      ..addRRect(aussen)
      ..addRRect(rr);
    s
      ..metall(rahmen, ton(_gold, -0.42 + 0.42 * an), h: 0, kante: w * 0.015)
      ..metall(kreisPfad(Offset(r.center.dx, r.top - w * 0.1), w * 0.09), ton(_gold, -0.35 + 0.4 * an), h: 0, kante: w * 0.012);
    for (final x in const [-1.0, 1.0]) {
      s.metall(ovalPfad(Offset(r.center.dx + x * w * 0.15, r.top - w * 0.07), w * 0.16, w * 0.09), ton(_gold, -0.4 + 0.4 * an), h: 0, kante: w * 0.01);
    }
    if (neu) c.drawRRect(aussen, Paint()..blendMode = BlendMode.plus..color = Color.fromRGBO(255, 190, 90, 0.12 * an));
  }

  /// Die Gestalt, die ihre Maske nicht abnimmt: weiß im Gesicht, ein alter Umhang mit Samtkragen, rotem Futter und einer Schließe. [nickt] zählt Sekunden.
  static void neunte(Canvas c, Size g, double? nickt) {
    c
      ..save()
      ..translate(g.width / 2, g.height * 1.42)
      ..scale(g.height / 20.5);
    Statuensaal.gestalt(c, 9, 0, art: Regung.nickt, regt: nickt);
    final s = Stift(c, 77);
    const rot = Color(0xFFA5222C), samt = Color(0xFF3A1A26);
    // Das Futter blitzt an beiden Seiten des Schlitzes hervor.
    for (final k in const [-1.0, 1.0]) {
      s
        ..koerper(Path()..moveTo(k * 0.2, -19.4)..quadraticBezierTo(k * 1.4, -13, k * 2.9, -3)..lineTo(k * 0.25, -3)..close(), rot, h: 0.1, glanz: 0.22, tief: 0.5, kante: 0.06)
        ..koerper(Path()..moveTo(0, -18.8)..cubicTo(k * 2.2, -18.6, k * 4.6, -19.4, k * 4.4, -21)..cubicTo(k * 3.6, -21.6, k * 2.6, -21.2, k * 2.2, -20.6)..quadraticBezierTo(k * 1.2, -19.8, 0, -19.9)..close(), samt, h: 0.15, glanz: 0.2, tief: 0.4, kante: 0.08);
    }
    // Zwei Löwenköpfe und ein Kettchen.
    for (final k in const [-1.0, 1.0]) {
      final o = Offset(k * 1.25, -18.9);
      for (var i = 0; i < 9; i++) {
        final a = i * math.pi * 2 / 9;
        s.metall(kreisPfad(o + Offset(math.cos(a), math.sin(a)) * 0.62, 0.32), const Color(0xFFD9A93C), h: 0, kante: 0.03);
      }
      s
        ..metall(kreisPfad(o, 0.62), const Color(0xFFF0C868), h: 0, kante: 0.04)
        ..kreis(o + const Offset(-0.22, -0.12), 0.09, const Color(0xFF3A2410))
        ..kreis(o + const Offset(0.22, -0.12), 0.09, const Color(0xFF3A2410))
        ..kreis(o + const Offset(0, 0.16), 0.12, const Color(0xFF5A3A18));
    }
    s.linie(Path()..moveTo(-0.7, -18.7)..quadraticBezierTo(0, -17.9, 0.7, -18.7), const Color(0xFFE2B75C), 0.2);
    c.restore();
  }

  /// Was im Glas zu sehen ist, wenn es ein Ding ist.
  static void ding(Canvas c, Size g, String was) {
    final f = fundstuecke[was], k = f == null ? 1.0 : math.min(g.width * 0.72 / f.breite, g.height * 0.6 / f.hoehe);
    c
      ..save()
      ..translate(g.width / 2, g.height * 0.56)
      ..scale(k);
    maleFundstueck(c, was, 7);
    c.restore();
  }
}
