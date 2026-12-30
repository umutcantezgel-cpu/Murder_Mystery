import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../stil/stil.dart';
import '../schreibprobe_spiel.dart';
import 'geraet.dart';
import 'protokoll.dart';
import 'stift.dart';

/// Die Schreibmaschine steht wie beim Protokoll, aber das Blatt hat große Zeichen, und der Zettel, um den es geht, hängt gleich darüber.
class Probenplan extends Protokollplan {
  Probenplan(super.frei, super.g, super.zahl) {
    zw = math.min(2.2, (platz.width - 7) / (SchreibprobeSpiel.spalten + 3));
    final b = zw * (SchreibprobeSpiel.spalten + 1.8), h = 3 * zeile + 1.8;
    probe = hoch ? Rect.fromLTWH(x - b / 2, platz.top + 0.4, b, h) : Rect.fromLTWH(zettel.center.dx - b / 2, zettel.top + 1.5, b, h);
    final unten = hoch ? zettel.bottom : (g.height > 60 ? g.height * 0.8 : zettel.bottom), n = (zahl / 2).ceil();
    feld2 = Size(zettel.width / 2, math.min((unten - zettel.top) / n, 11.8));
  }

  /// Breite eines Zeichens auf dem Blatt.
  late final double zw;

  /// Wo der Zettel hängt, der gerade nachgetippt wird.
  late final Rect probe;
  late final Size feld2;

  @override
  double get zeile => zw * 1.86;
  @override
  double get blattbreite => zw * (SchreibprobeSpiel.spalten + 3);
  @override
  Size get karte => Size(feld2.width - 1.4, feld2.height - 1.2);
  @override
  Offset ort(int i) => Offset(zettel.left + (i == zahl - 1 && zahl.isOdd ? (hoch ? 1 : 0.5) : i % 2 + 0.5) * feld2.width, zettel.top + (i ~/ 2 + 0.5) * feld2.height);

  /// Ist alles getippt, rückt das Blatt um so viele Zeilen höher, damit man auch die letzte ganz sieht.
  static const luft = 0.45;

  /// Wo der Zettel genau auf dem Getippten liegt.
  Offset auflage(int zeilen) => Offset(x, punkt.dy - (zeilen - 1 + luft) * zeile - (0.9 + zeile / 2) + probe.height / 2);

  /// Die Mitte eines Zeichens auf einem Zettel, der [g] groß ist, von seiner Mitte aus.
  static Offset stelle(({String z, int x, int y}) z, double zw) => Offset((z.x + 0.5 - SchreibprobeSpiel.spalten / 2) * zw, (z.y - 1) * zw * 1.86);
}

abstract final class Probenmaler {
  static const schwarz = Color(0xFF22202A), blau = Color(0xFF2C3F96), rot = Color(0xFFD0543A), gruen = Color(0xFF3E8A62);

  static Paint _z(Color f, double b) => Paint()
    ..color = f
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = b;

  static final _zeichen = <(String, Color), TextPainter>{};

  /// Ein Zeichen, so wie es eine Maschine mit dieser [macke] schreibt.
  static void zeichen(Canvas c, String z, String? macke, Offset o, double zw, int same, {Color farbe = schwarz}) {
    if (macke == 'fehlt') return;
    void mal(Color f) {
      final t = _zeichen[(z, f)] ??= TextPainter(text: TextSpan(text: z, style: TextStyle(fontFamily: MSchriftFamilie.papierMaschine, fontSize: 20, color: f)), textDirection: TextDirection.ltr)..layout();
      t.paint(c, Offset(-t.width / 2, -t.height / 2));
    }

    final m = zw * 1.62 / 20;
    c
      ..save()
      ..translate(o.dx, o.dy + ((same * 7919) % 13 - 6) * 0.008 * zw + (macke == 'hoch' ? -0.4 : (macke == 'tief' ? 0.4 : 0)) * zw)
      ..scale(m);
    if (macke == 'schief') c.rotate(0.36);
    if (macke == 'doppelt') {
      c
        ..save()
        ..translate(4.2, 1.2);
      mal(farbe.withValues(alpha: 0.5));
      c.restore();
    }
    mal(farbe.withValues(alpha: macke == 'blass' ? 0.34 : 0.94));
    if (macke == 'voll') c.drawOval(Rect.fromCenter(center: const Offset(0, 1.8), width: 6.4, height: 6.8), Paint()..color = farbe.withValues(alpha: 0.94));
    c.restore();
  }

  /// Alles, was auf einem Zettel steht. Null ist seine Mitte.
  static void text(Canvas c, Schreibzettel z, Map<String, String> macken, double zw, {int bis = 999, Color farbe = schwarz, int same = 0}) {
    for (final (i, k) in z.zeichen.take(bis).indexed) {
      zeichen(c, k.z, macken[k.z], Probenplan.stelle(k, zw), zw, same + i, farbe: farbe);
    }
  }

  /// Ein Büro bei Nacht: ein Rollo, und draußen leuchtet eine Reklame, mal rosa, mal türkis.
  static void raum(Canvas c, Probenplan p) {
    final s = Stift(c, 411), b = Rect.fromLTRB(p.hoch ? -1 : p.platz.left, -1, p.g.width + 1, p.walze + 9 * p.k);
    maleHolz(s, Path()..addRect(Offset.zero & p.g), const Color(0xFF3E2D27), h: 0);
    c
      ..save()
      ..clipRect(b)
      ..drawRect(b, Paint()..shader = ui.Gradient.linear(b.topLeft, b.bottomRight, const [Color(0xFF23404A), Color(0xFF1C2A38)]));
    final f = Rect.fromLTRB(math.max(b.left + 3, p.x - 34), b.top + 4, math.min(b.right - 3, p.x + 34), b.bottom - 5);
    c.drawRect(f, Paint()..shader = ui.Gradient.linear(f.topLeft, f.topRight, const [Color(0xFFE8689C), Color(0xFF7C5AA8), Color(0xFF2FA8B4)], const [0, 0.5, 1]));
    // Palmen vor dem Licht.
    for (final (x, h) in [(f.left + f.width * 0.22, 0.75), (f.left + f.width * 0.82, 0.6)]) {
      final o = Offset(x, f.bottom - f.height * h);
      s.linie(Path()..moveTo(x + 2, f.bottom)..quadraticBezierTo(x - 1.4, f.bottom - f.height * h * 0.5, o.dx, o.dy), const Color(0xFF1B2233), 1.1);
      for (var i = 0; i < 9; i++) {
        final w = math.pi + i * math.pi / 8, e = o + Offset(math.cos(w) * 7.4, math.sin(w) * 3.4 + 2.6);
        s.linie(Path()..moveTo(o.dx, o.dy)..quadraticBezierTo((o.dx + e.dx) / 2, math.min(o.dy, e.dy) - 2.4, e.dx, e.dy), const Color(0xFF1B2233), 0.9);
      }
    }
    for (var y = f.top; y < f.bottom; y += 2.5) {
      c
        ..drawRect(Rect.fromLTRB(f.left - 0.6, y, f.right + 0.6, y + 1.5), Paint()..color = const Color(0xFF2C4650))
        ..drawRect(Rect.fromLTRB(f.left - 0.6, y, f.right + 0.6, y + 0.3), Paint()..color = const Color(0x59FFC4DC));
    }
    for (final x in [f.left + 6, f.right - 6]) {
      s.strich(Offset(x, f.top), Offset(x, f.bottom), const Color(0xFF9FB4B8), 0.24);
    }
    c
      ..drawRect(b, Paint()..shader = ui.Gradient.radial(Offset(p.x, b.bottom), math.max(b.width, b.height), const [Color(0x33FFE2B0), Color(0x8C0A1018)]))
      ..restore();
    s.strich(Offset(b.left, b.bottom), Offset(b.right, b.bottom), const Color(0xFF1E1511), 0.7);
    if (!p.hoch) {
      final l = Rect.fromLTRB(-1, -1, p.platz.left, p.g.height + 1);
      c.drawRect(l, Paint()..shader = ui.Gradient.linear(l.topLeft, l.bottomLeft, const [Color(0xFF4A3B33), Color(0xFF2E2420)]));
      for (var i = 0; i < 700; i++) {
        s.kreis(Offset(s.z.zwischen(l.left, l.right), s.z.zwischen(l.top, l.bottom)), s.z.zwischen(0.08, 0.2), i.isEven ? const Color(0x2EFFE2B8) : const Color(0x33000000));
      }
      s.strich(l.topRight, l.bottomRight, const Color(0xFF17100C), 0.8);
    }
    s.hauch(Offset(p.x, p.platz.bottom - 3 * p.k), 38 * p.k, const Color(0x77000000));
  }

  /// Ein Zettel mit Reißzwecke oder ein Aufkleber mit buntem Streifen. Null ist die Mitte.
  static void zettel(Canvas c, Size g, Schreibzettel z, int nr, double zw, {bool durchsichtig = false}) {
    final s = Stift(c, 70 + nr), r = Rect.fromCenter(center: Offset.zero, width: g.width, height: g.height), b = Path()..addRRect(RRect.fromRectAndRadius(r, Radius.circular(z.etikett ? 1.1 : 0.2)));
    final f = z.etikett ? const Color(0xFFFBFAF4) : const [Color(0xFFF3E7C6), Color(0xFFF0DFCB), Color(0xFFE6E8D6), Color(0xFFEDE3DC)][nr % 4];
    if (durchsichtig) {
      c
        ..drawPath(b, Paint()..color = f.withValues(alpha: 0.5))
        ..drawPath(b, _z(const Color(0x8C6A5236), 0.2));
    } else {
      s.papier(b, f, h: 0.6);
    }
    if (z.etikett) {
      c
        ..save()
        ..clipPath(b)
        ..drawRect(Rect.fromLTWH(r.left, r.top, r.width, g.height * 0.09), Paint()..color = const Color(0xFFE8689C))
        ..drawRect(Rect.fromLTWH(r.left, r.bottom - g.height * 0.09, r.width, g.height * 0.09), Paint()..color = const Color(0xFF2FA8B4))
        ..restore();
    }
    text(c, z, z.macken, zw, farbe: blau, same: nr * 31);
    if (!z.etikett && !durchsichtig) s.koerper(kreisPfad(Offset(0, r.top + 0.3), 0.75), const [Color(0xFFE8689C), Color(0xFF2FA8B4), Color(0xFFE9B44C)][nr % 3], h: 0.3);
  }

  /// Ein grüner Haken oder ein rotes Kreuz, mit dem Buntstift.
  static void haken(Canvas c, Offset o, double r, bool gut) {
    final p = gut ? (Path()..moveTo(-r, 0)..lineTo(-r * 0.25, r * 0.75)..lineTo(r * 1.1, -r * 0.9)) : (Path()..moveTo(-r * 0.8, -r * 0.8)..lineTo(r * 0.8, r * 0.8)..moveTo(r * 0.8, -r * 0.8)..lineTo(-r * 0.8, r * 0.8));
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..drawCircle(Offset.zero, r * 1.7, Paint()..color = const Color(0xFFFBF6E8))
      ..drawCircle(Offset.zero, r * 1.7, _z(gut ? gruen : rot, r * 0.24))
      ..drawPath(p, _z(gut ? gruen : rot, r * 0.5))
      ..restore();
  }

  /// Ein Kringel mit dem Buntstift um ein Zeichen, [da] ist, wie weit er schon gezogen ist.
  static void kringel(Canvas c, Offset o, double r, double da, int same) {
    if (da <= 0) return;
    final p = Path(), n = (26 * da).ceil();
    for (var i = 0; i <= n; i++) {
      final w = -1.9 + i / 26 * 7.1 + same, g = r * (1 + 0.1 * math.sin(i * 0.5 + same) + i * 0.004), q = o + Offset(math.cos(w) * g, math.sin(w) * g * 1.16);
      i == 0 ? p.moveTo(q.dx, q.dy) : p.lineTo(q.dx, q.dy);
    }
    c.drawPath(p, _z(rot, r * 0.26));
  }
}
