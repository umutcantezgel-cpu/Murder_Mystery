import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../game/scene/figure_painter.dart';
import '../blitz_spiel.dart';
import 'geraet.dart' show maleHolz, messing;
import 'stift.dart';

/// Ein Gewölbe mit einer Eisentür, durch die jemand geht. Hochkant hängen die Bilder oben an der Leine, quer rechts an der Wand.
class Blitzplan {
  Blitzplan(Rect frei, this.g, this.bilder) {
    hoch = g.height > g.width;
    if (hoch) {
      fotoBreit = math.min(10.4, (g.width - 3) / bilder - 0.8);
      boden = math.min(frei.bottom - 18, g.height - 38);
      mass = math.min((boden - frei.top - fotoBreit * 1.3 - 9) / 74, g.width / 82);
      tuerX = g.width * 0.7;
      suppe = Offset(g.width * 0.27, boden + 14 * mass + 6);
      leine = frei.top + 1.2;
      uhr = Offset(g.width * 0.24, boden - 66 * mass);
      laden = Offset(g.width / 2, leine + fotoBreit * 1.24 + 4.2);
    } else {
      final reihen = (bilder / 2).ceil();
      fotoBreit = math.min(11, (g.height - 11 - frei.top) / reihen / 1.24 - 1);
      boden = g.height - 9.5;
      mass = math.min((boden - frei.top) / 66, 0.62);
      tuerX = (g.width - 2 * fotoBreit) * 0.66;
      suppe = Offset(g.width * 0.13, boden + 2);
      leine = frei.top + 0.6;
      uhr = Offset(g.width * 0.3, boden - 53 * mass);
      laden = Offset(tuerX, math.max(4, boden - 73 * mass));
    }
  }

  final Size g;
  final int bilder;
  late final bool hoch;

  /// Auf dieser Linie gehen alle, und so groß sind sie.
  late final double boden, mass, tuerX, leine, fotoBreit;
  late final Offset suppe, uhr, laden;

  double get kante => boden - 7 * mass;
  Rect get tuer => Rect.fromLTRB(tuerX - 15 * mass, kante - 62 * mass, tuerX + 15 * mass, kante);

  /// So weit reicht der Blitz.
  double get kreis => 31 * mass;

  Offset fuss(Vorbeistand s) => Offset(ui.lerpDouble(-12 * mass, tuerX, s.weg)!, boden - s.durch * 7 * mass);
  Offset brust(Vorbeistand s) => fuss(s) - Offset(0, 34 * mass);
  bool trifft(Offset p, Vorbeistand s) => (p - brust(s)).distance < kreis;
  bool trifftSuppe(Offset p) => (p - suppe + Offset(0, 5 * mass)).distance < 15 * mass;

  /// Wo das Bild [k] hängt, von oben Mitte aus.
  Offset haken(int k) => hoch
      ? Offset(g.width / 2 + (k - (bilder - 1) / 2) * (fotoBreit + 0.8), leine + 0.5 * math.sin((k + 0.5) / bilder * math.pi))
      : Offset(g.width - fotoBreit * (k.isEven ? 1.62 : 0.55) - 1, leine + (k ~/ 2) * (fotoBreit * 1.24 + 1));
}

/// Malt das Gewölbe bei Licht und im Dunkeln, die Tür, wer davorsteht, und die fertigen Bilder.
abstract final class Blitzmaler {
  static final figuren = FigurePainter();
  static const _tinte = Color(0xFF17120E);

  /// Im Dunkeln bleibt von allem nur ein blauer Rest.
  static const nacht = ColorFilter.matrix([
    0.050, 0.080, 0.020, 0, 3, //
    0.050, 0.090, 0.025, 0, 5,
    0.075, 0.120, 0.050, 0, 13,
    0, 0, 0, 1, 0,
  ]);

  static Path _bogen(Rect r, [double mehr = 0]) {
    final b = r.inflate(mehr), h = b.width / 2;
    return Path()
      ..moveTo(b.left, r.bottom)
      ..lineTo(b.left, b.top + h * 0.8)
      ..arcToPoint(Offset(b.right, b.top + h * 0.8), radius: Radius.elliptical(h, h * 0.8))
      ..lineTo(b.right, r.bottom)
      ..close();
  }

  static void raum(Canvas c, Blitzplan p) {
    final s = Stift(c, 408), g = p.g, m = p.mass, wand = Rect.fromLTRB(0, 0, g.width, p.kante);
    c.drawRect(wand, Paint()..color = const Color(0xFF8D7B66));
    // Quader, jede Lage um einen halben Stein versetzt.
    final hoehe = 9.0 * m;
    var lage = 0;
    for (var y = p.kante; y > -hoehe; y -= hoehe, lage++) {
      for (var x = lage.isEven ? 0.0 : -8 * m; x < g.width;) {
        final b = s.z.zwischen(13, 20) * m, f = misch(const Color(0xFFA08C73), const Color(0xFF75644F), s.z.naechste());
        final stein = RRect.fromRectAndRadius(Rect.fromLTRB(x + 0.16, y - hoehe + 0.16, x + b - 0.16, y - 0.16), Radius.circular(1.1 * m));
        c
          ..drawRRect(stein, Paint()..shader = ui.Gradient.linear(stein.outerRect.topLeft, stein.outerRect.bottomRight, [ton(f, 0.16), f, ton(f, -0.2)], const [0, 0.4, 1]))
          ..drawRRect(stein, Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.14
            ..color = const Color(0x66241A10));
        x += b;
      }
    }
    s.koernung(Path()..addRect(wand), 900, const Color(0x24FFF0D8), const Color(0x2A1A0E04), r: 0.12);
    // Zwei Gurtbögen tragen die Decke und werfen Schatten.
    for (final x in [p.tuerX - 46 * m, p.tuerX + 30 * m, p.tuerX - 122 * m, p.tuerX + 106 * m]) {
      final pfeiler = Rect.fromLTRB(x, -2, x + 9 * m, p.kante + 1.5 * m);
      s.schatten(Path()..addRect(pfeiler), h: 2.2 * m, staerke: 0.5);
      c.drawRect(pfeiler, Paint()..shader = ui.Gradient.linear(pfeiler.topLeft, pfeiler.topRight, const [Color(0xFFB7A286), Color(0xFF9A8468), Color(0xFF64533F)], const [0, 0.45, 1]));
      for (var y = p.kante - 11 * m; y > 0; y -= 11 * m) {
        s.strich(Offset(x, y), Offset(x + 9 * m, y), const Color(0x77281C10), 0.2);
      }
      s.koerper(eckPfad(Offset(x + 4.5 * m, p.kante), 13 * m, 4 * m, 0.4), const Color(0xFF9A8468), h: 0.4);
    }
    c.drawRect(Rect.fromLTWH(0, 0, g.width, p.kante), Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(0, p.kante), const [Color(0xAA1A120A), Color(0x221A120A), Color(0x00000000)], const [0, 0.5, 1]));
    // Fußboden aus Platten, die zum Betrachter hin größer werden.
    final flur = Rect.fromLTRB(0, p.kante, g.width, g.height);
    c.drawRect(flur, Paint()..shader = ui.Gradient.linear(flur.topCenter, flur.bottomCenter, const [Color(0xFF6E5D49), Color(0xFF8A7760), Color(0xFF594A39)], const [0, 0.35, 1]));
    var y = p.kante, h = 3.4 * m, k = 0;
    final flucht = Offset(p.tuerX, p.kante - 60 * m);
    while (y < g.height) {
      y += h;
      h *= 1.42;
      s.strich(Offset(0, y), Offset(g.width, y), const Color(0x66251A10), 0.24);
      for (var x = -40.0; x < 40; x++) {
        final u = p.tuerX + (x + (k.isEven ? 0 : 0.5)) * 15 * m, a = Offset(u, y), auf = (y - h / 1.42 - flucht.dy) / (y - flucht.dy);
        final b = Offset.lerp(flucht, a, auf)!;
        if (math.max(a.dx, b.dx) > 0 && math.min(a.dx, b.dx) < g.width) s.strich(b, a, const Color(0x4D251A10), 0.2);
      }
      k++;
    }
    c.drawRect(Rect.fromLTWH(0, p.kante, g.width, 3 * m), Paint()..shader = ui.Gradient.linear(Offset(0, p.kante), Offset(0, p.kante + 3 * m), const [Color(0x88140C06), Color(0x00140C06)]));
    _regal(c, s, p);
    // Die Fassung der Tür: keilförmige Steine um den Bogen.
    final t = p.tuer, r = t.width / 2;
    s.schatten(_bogen(t, 4.6 * m), h: 0.7, staerke: 0.6);
    c.drawPath(_bogen(t, 4.6 * m), Paint()..color = const Color(0xFFAD9A7E));
    for (var i = 0; i <= 9; i++) {
      final w = math.pi + i / 9 * math.pi, o = Offset(t.center.dx, t.top + r * 0.8);
      s.strich(o + Offset(math.cos(w) * r, math.sin(w) * r * 0.8), o + Offset(math.cos(w) * (r + 4.6 * m), math.sin(w) * (r * 0.8 + 4.6 * m)), const Color(0x99302214), 0.26);
    }
    for (var i = 1; i < 5; i++) {
      for (final x in [t.left - 4.6 * m, t.right]) {
        s.strich(Offset(x, t.bottom - i * 9.5 * m), Offset(x + 4.6 * m, t.bottom - i * 9.5 * m), const Color(0x99302214), 0.26);
      }
    }
    s.linie(_bogen(t, 4.6 * m), const Color(0x99302214), 0.2);
    _tisch(c, s, p);
  }

  /// Ein Wandbrett mit Kerzenresten und einem Schild.
  static void _regal(Canvas c, Stift s, Blitzplan p) {
    final m = p.mass, x = p.hoch ? p.g.width * 0.24 : p.g.width * 0.3, y = p.boden - 34 * m;
    maleHolz(s, Path()..addRect(Rect.fromCenter(center: Offset(x, y), width: 26 * m, height: 2 * m)), const Color(0xFF6B4527), h: 0.5);
    for (final (dx, h, f) in const [(-9.5, 5.0, Color(0xFFF0E4C8)), (-5.0, 7.5, Color(0xFFE9D3A4)), (0.5, 4.0, Color(0xFFF4EAD2)), (4.5, 6.4, Color(0xFFDDE4EA)), (9.0, 3.4, Color(0xFFEFDCB4))]) {
      final o = Offset(x + dx * m, y - m);
      s.koerper(Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTRB(o.dx - 1.5 * m, o.dy - h * m, o.dx + 1.5 * m, o.dy), Radius.circular(0.5 * m))), f, h: 0.2);
      s.strich(o - Offset(0, h * m), o - Offset(-0.3 * m, (h + 1.3) * m), _tinte, 0.16);
    }
  }

  /// Vorn steht der Tisch, und darauf das, was die Kamera am liebsten mag.
  static void _tisch(Canvas c, Stift s, Blitzplan p) {
    final m = p.mass, o = p.suppe, g = p.g, breit = p.hoch ? g.width * 0.62 : 74 * m;
    final platte = Rect.fromLTRB(-3, o.dy + 2 * m, p.hoch ? breit : math.min(breit, g.width * 0.32), o.dy + 11 * m);
    final tuch = Path()
      ..moveTo(platte.left, platte.top)
      ..lineTo(platte.right - 3 * m, platte.top)
      ..lineTo(platte.right + 2 * m, platte.bottom)
      ..lineTo(platte.right + 2 * m, g.height + 2)
      ..lineTo(platte.left, g.height + 2)
      ..close();
    s.schatten(tuch, h: 1.6 * m, staerke: 0.6);
    c.drawPath(tuch, Paint()..shader = ui.Gradient.linear(platte.topLeft, Offset(platte.left, platte.bottom + 20 * m), const [Color(0xFFF1E6CE), Color(0xFFDCCDAE), Color(0xFFA99672)], const [0, 0.45, 1]));
    s.strich(platte.bottomLeft, platte.bottomRight + Offset(2 * m, 0), const Color(0x55584428), 0.24);
    for (var x = platte.left + 5 * m; x < platte.right; x += 7.5 * m) {
      s.strich(Offset(x, platte.bottom), Offset(x + s.z.zwischen(-1, 1) * m, g.height), const Color(0x28483418), 0.5);
    }
    // Der Suppentopf mit Kelle, daneben zwei Teller.
    for (final dx in const [14.0, 23.0]) {
      if (o.dx + (dx + 5) * m > platte.right) continue;
      s
        ..koerper(ovalPfad(o + Offset(dx * m, 6 * m), 8 * m, 3 * m), const Color(0xFFE7ECEA), h: 0.25)
        ..linie(ovalPfad(o + Offset(dx * m, 6 * m), 5.6 * m, 1.9 * m), const Color(0x66677C88), 0.14);
    }
    final topf = Path()
      ..moveTo(o.dx - 8 * m, o.dy - 5 * m)
      ..lineTo(o.dx - 7.4 * m, o.dy + 5 * m)
      ..quadraticBezierTo(o.dx, o.dy + 8 * m, o.dx + 7.4 * m, o.dy + 5 * m)
      ..lineTo(o.dx + 8 * m, o.dy - 5 * m)
      ..close();
    s
      ..koerper(topf, const Color(0xFF3F6E72), glanz: 0.34, tief: 0.4, h: 0.8)
      ..koerper(ovalPfad(o - Offset(0, 5 * m), 16.6 * m, 5 * m), const Color(0xFF2F565A), h: 0)
      ..koerper(ovalPfad(o - Offset(0, 4.8 * m), 14 * m, 3.7 * m), const Color(0xFFC98A3C), h: 0);
    for (var i = 0; i < 16; i++) {
      s.kreis(o + Offset(s.z.zwischen(-5.6, 5.6) * m, (-4.8 + s.z.zwischen(-1, 1)) * m), 0.42 * m, i.isEven ? const Color(0xFFE6B467) : const Color(0xFF9A5E22));
    }
    s
      ..strang(Path()
        ..moveTo(o.dx + 3 * m, o.dy - 5 * m)
        ..quadraticBezierTo(o.dx + 7 * m, o.dy - 13 * m, o.dx + 12 * m, o.dy - 15 * m), const Color(0xFFB9BEC2), 1.0 * m)
      ..strang(Path()
        ..moveTo(o.dx - 8 * m, o.dy - 2 * m)
        ..quadraticBezierTo(o.dx - 11.5 * m, o.dy - 1 * m, o.dx - 7.8 * m, o.dy + 1.4 * m), const Color(0xFF274A4E), 1.1 * m);
  }

  /// Hinter der Tür brennt auf der Treppe Licht.
  static void treppe(Canvas c, Blitzplan p) {
    final t = p.tuer, m = p.mass, b = _bogen(t);
    c
      ..save()
      ..clipPath(b)
      ..drawRect(t.inflate(1), Paint()..shader = ui.Gradient.radial(t.topCenter + Offset(6 * m, 20 * m), 52 * m, const [Color(0xFFFFE3A4), Color(0xFFE9A64E), Color(0xFF7A4720)], const [0, 0.42, 1]));
    for (var i = 0; i < 7; i++) {
      final y = t.bottom - i * 5.4 * m, x = t.left + i * 2.2 * m;
      c
        ..drawRect(Rect.fromLTRB(x, y - 5.4 * m, t.right + 2, y), Paint()..color = Color.lerp(const Color(0xFF8D5A2C), const Color(0xFFE0A050), i / 7)!)
        ..drawRect(Rect.fromLTRB(x, y - 5.4 * m, t.right + 2, y - 4.5 * m), Paint()..color = const Color(0x80FFE7B4));
    }
    c.restore();
  }

  /// Der Lichtstreifen, der im Dunkeln durch die offene Tür fällt.
  static void schein(Canvas c, Blitzplan p, double auf) {
    if (auf < 0.02) return;
    final t = p.tuer, m = p.mass, breit = t.width * auf;
    final fleck = Path()
      ..moveTo(t.left, p.kante)
      ..lineTo(t.left + breit, p.kante)
      ..lineTo(t.left + breit - 6 * m, p.kante + 34 * m)
      ..lineTo(t.left - 26 * m, p.kante + 34 * m)
      ..close();
    c
      ..drawPath(fleck, Paint()..shader = ui.Gradient.linear(Offset(0, p.kante), Offset(0, p.kante + 34 * m), [Color.fromRGBO(255, 196, 110, 0.5 * auf), const Color(0x00FFC46E)]))
      ..drawCircle(t.center, 44 * m, Paint()
        ..blendMode = BlendMode.plus
        ..shader = ui.Gradient.radial(t.center, 44 * m, [Color.fromRGBO(255, 180, 90, 0.2 * auf), const Color(0x00FFB45A)]));
  }

  /// Das Türblatt aus Eisen, rechts in den Angeln.
  static void blatt(Canvas c, Blitzplan p, double auf) {
    final t = p.tuer, m = p.mass, k = 1 - 0.86 * auf;
    c
      ..save()
      ..translate(t.right, 0)
      ..scale(k, 1)
      ..translate(-t.right, 0);
    final b = _bogen(t, -0.2);
    c
      ..drawPath(b, Paint()..shader = ui.Gradient.linear(t.topLeft, t.bottomRight, const [Color(0xFF6E7476), Color(0xFF4A5052), Color(0xFF33383A), Color(0xFF4F5557)], const [0, 0.35, 0.8, 1]))
      ..save()
      ..clipPath(b);
    for (final y in [t.top + 20 * m, t.top + 39 * m, t.top + 56 * m]) {
      final band = Rect.fromLTWH(t.left, y, t.width, 3.4 * m);
      c
        ..drawRect(band.shift(Offset(0, 0.5 * m)), Paint()..color = const Color(0x66101214))
        ..drawRect(band, Paint()..shader = ui.Gradient.linear(band.topCenter, band.bottomCenter, const [Color(0xFF8A9092), Color(0xFF5A6062), Color(0xFF3C4244)], const [0, 0.4, 1]));
      for (var i = 0; i < 6; i++) {
        final o = Offset(t.left + (2.6 + i * 5) * m, y + 1.7 * m);
        c
          ..drawCircle(o, 0.95 * m, Paint()..color = const Color(0xFF24282A))
          ..drawCircle(o - Offset(0.2 * m, 0.25 * m), 0.6 * m, Paint()..color = const Color(0xFFA9AFB1));
      }
    }
    c
      ..drawRect(Rect.fromLTWH(t.center.dx - 0.2 * m, t.top, 0.4 * m, t.height), Paint()..color = const Color(0x55101214))
      ..restore();
    final ring = Offset(t.left + 5 * m, t.top + 34 * m);
    c
      ..drawCircle(ring, 2.5 * m, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9 * m
        ..color = const Color(0xFF1E2224))
      ..drawCircle(ring - Offset(0.2 * m, 0.2 * m), 2.5 * m, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.4 * m
        ..color = messing)
      ..drawPath(b, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.22
        ..color = const Color(0xCC15181A))
      ..drawPath(b, Paint()..color = Color.fromRGBO(8, 6, 4, 0.55 * auf))
      ..restore();
  }

  static void uhr(Canvas c, Blitzplan p, double minuten, {double glimmt = 0}) {
    final o = p.uhr, r = 6.6 * p.mass;
    if (glimmt < 1) {
      c
        ..drawCircle(o + const Offset(0.3, 0.4), r * 1.13, Paint()
          ..color = const Color(0x88080504)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.5))
        ..drawCircle(o, r * 1.13, Paint()..color = const Color(0xFF6B4527))
        ..drawCircle(o, r, Paint()..color = const Color(0xFFF2E9D4));
      for (var i = 0; i < 12; i++) {
        final d = Offset.fromDirection(i / 6 * math.pi, r);
        c.drawLine(o + d * 0.92, o + d * (i % 3 == 0 ? 0.7 : 0.82), Paint()
          ..strokeWidth = r * (i % 3 == 0 ? 0.1 : 0.05)
          ..color = _tinte);
      }
    }
    final farbe = Color.lerp(_tinte, const Color(0xFFB8F2A6), glimmt)!;
    for (final (w, l, b) in [(minuten / 720 * math.pi * 2, 0.5, 0.13), (minuten / 60 * math.pi * 2, 0.8, 0.09)]) {
      c.drawLine(o, o + Offset(math.sin(w), -math.cos(w)) * r * l, Paint()
        ..strokeWidth = r * b
        ..strokeCap = StrokeCap.round
        ..color = farbe);
    }
    c.drawCircle(o, r * 0.1, Paint()..color = farbe);
  }

  /// Wer gerade vorbeikommt, bei Licht. [zeit] ist die im Gang, damit ein Bild genau diesen Augenblick festhält.
  static void figur(Canvas c, Blitzplan p, FigureLook look, Vorbeigang g, Vorbeistand s, double zeit, {double geblendet = 0}) {
    if (!s.da) return;
    final m = p.mass * (1 - 0.12 * s.durch), vorn = s.weg > 0.99 && s.tuer > 0;
    // Hinein geht es mit dem Rücken zur Kamera, heraus mit dem Gesicht.
    final facing = vorn
        ? (g.zurueck ? math.pi / 4 : -math.pi / 4 - math.pi / 2 * math.min(1, s.tuer * 1.6))
        : s.blick > 0
        ? -math.pi / 4
        : 3 * math.pi / 4;
    final ruck = g.art == Gangart.klemmt && s.durch > 0.35 && s.durch < 0.45 ? math.sin(zeit * 26) : 0.0;
    c.save();
    // Wer auf der Schwelle steht, verschwindet hinter dem Rahmen.
    if (s.durch > 0.25) c.clipPath(_bogen(p.tuer));
    final fuss = p.fuss(s);
    c
      ..translate(fuss.dx + ruck * 0.4 * m, fuss.dy)
      ..rotate(ruck * 0.03 + (geblendet > 0.4 ? 0.05 * math.sin(geblendet * 9) : 0))
      ..scale(m);
    final hoch = g.traegt == 'handy', leise = g.art == Gangart.schleicht;
    if (g.traegt == 'tasche' && vorn == false) _tasche(c, Offset(-s.blick * 9, -21), 1);
    figuren.standing(
      c,
      Offset.zero,
      look,
      facing: facing,
      walk: zeit * (leise ? 6 : 8.5),
      moveAmt: s.tempo * (leise ? 0.7 : 1),
      ruhe: zeit,
      hocke: leise ? 0.25 : 0,
      taetigkeit: hoch && vorn ? Taetigkeit.winken : g.art == Gangart.sucht && s.tempo == 0 ? Taetigkeit.umsehen : Taetigkeit.keine,
      taetigkeitsGrad: 1,
      taetigkeitsZeit: hoch ? 0 : zeit,
      traegt: g.traegt == 'licht' ? Last.taschenlampe : g.traegt == 'laterne' ? Last.laterne : null,
    );
    if (g.traegt == 'tasche' && vorn) _tasche(c, Offset(11 + ruck, -20), 1.12);
    if (hoch) handy(c, _handyOrt(s, vorn: vorn), aermel: vorn ? null : look.coat);
    if (geblendet > 0.4) {
      for (var i = 0; i < 4; i++) {
        final w = geblendet * 3 + i * math.pi / 2;
        c.drawCircle(Offset(math.cos(w) * 9, -57 + math.sin(w) * 2.6), 1.2, Paint()..color = const Color(0xFFFFE08A));
      }
    }
    c.restore();
  }

  static Offset _handyOrt(Vorbeistand s, {required bool vorn}) => vorn ? const Offset(16, -55) : Offset(s.blick * 9, -57);

  /// Von hinten sieht man den leuchtenden Schirm.
  static void handy(Canvas c, Offset o, {Color? aermel}) {
    final r = RRect.fromRectAndRadius(Rect.fromCenter(center: o, width: 5, height: 8.4), const Radius.circular(0.9));
    if (aermel != null) {
      // Beim Gehen streckt er den Arm nach oben.
      for (final (b, f) in [(5.2, _tinte), (3.8, aermel)]) {
        c.drawLine(o + const Offset(0, 5), Offset(o.dx * 0.35, -31), Paint()
          ..strokeWidth = b
          ..strokeCap = StrokeCap.round
          ..color = f);
      }
    }
    c
      ..drawRRect(r.inflate(0.5), Paint()..color = const Color(0xFF15161A))
      ..drawRRect(r, Paint()..color = const Color(0xFFCFE6FF));
  }

  /// Eine Reisetasche, in die ein ganzer Abend passt.
  static void _tasche(Canvas c, Offset o, double k) {
    final r = RRect.fromRectAndRadius(Rect.fromCenter(center: o, width: 21 * k, height: 14 * k), Radius.circular(4 * k));
    c
      ..drawPath(
        Path()
          ..moveTo(o.dx - 6 * k, o.dy - 6 * k)
          ..quadraticBezierTo(o.dx, o.dy - 17 * k, o.dx + 6 * k, o.dy - 6 * k),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = const Color(0xFF3A2A1C),
      )
      ..drawRRect(r.inflate(0.7), Paint()..color = _tinte)
      ..drawRRect(r, Paint()..shader = ui.Gradient.linear(r.outerRect.topLeft, r.outerRect.bottomRight, const [Color(0xFF7B8F5E), Color(0xFF52663C), Color(0xFF364626)], const [0, 0.5, 1]))
      ..drawLine(Offset(r.left + 2, o.dy - 3 * k), Offset(r.right - 2, o.dy - 3 * k), Paint()
        ..strokeWidth = 0.9
        ..color = const Color(0xFFD9C27A));
    for (final x in const [-5.0, 5.0]) {
      c.drawRect(Rect.fromLTWH(o.dx + x * k - 1, o.dy - 7 * k, 2, 14 * k), Paint()..color = const Color(0xFF3A2A1C));
    }
  }

  /// Was im Dunkeln von selbst leuchtet: der Schirm, das kleine Licht, und bei manchem das Grinsen.
  static void leuchtet(Canvas c, Blitzplan p, Vorbeigang g, Vorbeistand s, double zeit) {
    if (!s.da || s.durch > 0.6) return;
    final m = p.mass, fuss = p.fuss(s), vorn = s.weg > 0.99 && s.tuer > 0;
    void schimmer(Offset o, double r, Color f) => c.drawCircle(o, r, Paint()
      ..blendMode = BlendMode.plus
      ..shader = ui.Gradient.radial(o, r, [f, f.withValues(alpha: 0)]));
    switch (g.traegt) {
      case 'handy':
        final o = fuss + _handyOrt(s, vorn: vorn) * m;
        schimmer(o, 15 * m, const Color(0x66A8D0FF));
        c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: o, width: 5 * m, height: 8.4 * m), Radius.circular(0.9 * m)), Paint()..color = const Color(0xFFD8ECFF));
      case 'licht':
        final hand = fuss + Offset(s.blick * 9 * m, -20 * m), ziel = hand + Offset(s.blick * 26 * m, 19 * m);
        // Vor der Tür zeigt das Licht nach vorn, da sieht man von hinten nur noch einen Saum.
        if (vorn) return schimmer(fuss - Offset(0, 24 * m), 22 * m, const Color(0x44FFF2C8));
        c.drawPath(
          Path()
            ..moveTo(hand.dx, hand.dy)
            ..lineTo(ziel.dx - 9 * m, ziel.dy)
            ..lineTo(ziel.dx + 9 * m, ziel.dy)
            ..close(),
          Paint()
            ..blendMode = BlendMode.plus
            ..shader = ui.Gradient.radial(hand, 34 * m, const [Color(0x70FFF2C8), Color(0x00FFF2C8)]),
        );
        schimmer(hand, 5 * m, const Color(0xCCFFF6DA));
        final z = fuss + Offset(s.blick * 4.2 * m, -44.5 * m);
        c.drawArc(Rect.fromCenter(center: z, width: 5.4 * m, height: 4.4 * m), 0.2, math.pi - 0.4, false, Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3 * m
          ..color = const Color(0xDDF4F6EE));
      case 'laterne':
        schimmer(fuss + Offset(s.blick * 8 * m, -16 * m), 26 * m, Color.fromRGBO(255, 200, 110, 0.5 + 0.05 * math.sin(zeit * 11)));
    }
  }

  /// Alle zusammen vor der Tür, für das letzte Bild. Beim Blitz hat jeder die Augen zu.
  static void gruppe(Canvas c, Blitzplan p, List<FigureLook> wer, double t, {required bool zu}) {
    final m = p.mass * 0.94, weit = math.min(15.5 * m, p.g.width * (p.hoch ? 0.9 : 0.5) / math.max(1, wer.length));
    final mitte = p.hoch ? p.g.width / 2 : p.tuerX - 6 * m;
    for (final (i, l) in wer.indexed) {
      c
        ..save()
        ..translate(mitte + (i - (wer.length - 1) / 2) * weit, p.boden + (i.isEven ? 2.4 : -0.6) * m)
        ..scale(m);
      figuren.standing(c, Offset.zero, l, facing: math.pi / 4, ruhe: t + i * 1.7, taetigkeit: i == 1 ? Taetigkeit.winken : Taetigkeit.keine, taetigkeitsGrad: 1, taetigkeitsZeit: t, schlaeft: zu);
      c.restore();
    }
  }

  /// Ein Abzug mit weißem Rand, an einer Klammer. [o] ist oben in der Mitte, [auf] sein Entwickeln von null bis eins.
  static void abzug(Canvas c, Offset o, double breit, ui.Image? bild, {double auf = 1, double dreht = 0, bool klammer = true}) {
    final h = breit * 1.24, rand = breit * 0.07;
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(dreht);
    final r = Rect.fromLTWH(-breit / 2, 0, breit, h), feld = Rect.fromLTRB(r.left + rand, r.top + rand, r.right - rand, r.top + rand + (breit - 2 * rand));
    if (bild == null) {
      // Noch leer: nur der Umriss, in den ein Bild gehört.
      c.drawRRect(RRect.fromRectAndRadius(r.deflate(0.1), const Radius.circular(0.3)), Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.18
        ..color = const Color(0x55F2E8D2));
    } else {
      c
        ..drawRect(r.shift(const Offset(0.35, 0.5)), Paint()
          ..color = const Color(0x99050302)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.5))
        ..drawRect(r, Paint()..color = const Color(0xFFF7F1E4))
        ..drawImageRect(bild, Offset.zero & Size(bild.width.toDouble(), bild.height.toDouble()), feld, Paint()..filterQuality = FilterQuality.medium);
      if (auf < 1) c.drawRect(feld, Paint()..color = Color.fromRGBO(238, 226, 196, 1 - auf));
    }
    if (klammer) {
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: const Offset(0, 0.2), width: breit * 0.13, height: breit * 0.26), const Radius.circular(0.2)), Paint()..color = const Color(0xFFC89A5A));
    }
    c.restore();
  }

  /// Der Blitz lädt: eine Zacke und ein Balken.
  static void ladung(Canvas c, Blitzplan p, double voll, double t) {
    final o = p.laden, bereit = voll >= 1, f = bereit ? const Color(0xFFFFE27A) : const Color(0xFF9FB6CC);
    c.drawPath(
      vieleck([for (final (x, y) in const [(0.5, -2.0), (-1.1, 0.3), (-0.1, 0.3), (-0.6, 2.0), (1.1, -0.5), (0.1, -0.5)]) o + Offset(x - 7.4, y)]),
      Paint()..color = f,
    );
    final r = Rect.fromLTWH(o.dx - 5.4, o.dy - 0.7, 13, 1.4);
    c
      ..drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(0.7)), Paint()..color = const Color(0x66000000))
      ..drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(r.left, r.top, r.width * voll, r.height), const Radius.circular(0.7)), Paint()..color = f)
      ..drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(0.7)), Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.16
        ..color = const Color(0x99FFFFFF));
  }

  /// Der Rahmen des Suchers um [o].
  static void sucher(Canvas c, Offset o, double r, {required bool bereit}) {
    final f = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.32
      ..strokeCap = StrokeCap.round
      ..color = bereit ? const Color(0xE6FFE27A) : const Color(0x88C8D4E0);
    for (final (x, y) in const [(-1.0, -1.0), (1.0, -1.0), (1.0, 1.0), (-1.0, 1.0)]) {
      final e = o + Offset(x * r, y * r * 0.8), l = r * 0.32;
      c
        ..drawLine(e, e - Offset(x * l, 0), f)
        ..drawLine(e, e - Offset(0, y * l), f);
    }
    c.drawCircle(o, 0.3, Paint()..color = f.color);
  }
}
