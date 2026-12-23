import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../stil/stil.dart';
import 'stift.dart';

/// Bausteine für Geräte auf dem Tisch: Holzkasten, gebürstete Platte, Schrauben,
/// Tasten, Drehknöpfe, Schirm. Licht von links oben, Maße in Einheiten der Szene.

const gold = Color(0xFFFFC95E), kreide = Color(0xFFF3EAD6), messing = Color(0xFFC79A3F);

/// Gehäuse aus Holz mit Fugen und Maserung.
void maleHolz(Stift s, Path p, Color f, {double h = 1.4}) {
  s.schatten(p, h: h, staerke: 0.7);
  final c = s.c, b = p.getBounds();
  c
    ..save()
    ..clipPath(p)
    ..drawRect(b, Paint()..shader = ui.Gradient.linear(b.topLeft, b.bottomRight, [ton(f, 0.2), f, ton(f, -0.4)], const [0, 0.5, 1]));
  for (var i = 0; i < b.height * 2.2; i++) {
    final y = s.z.zwischen(b.top, b.bottom), x = s.z.zwischen(b.left - 10, b.right), w = s.z.zwischen(8, 34), k = s.z.zwischen(-0.5, 0.5);
    final m = Path()
      ..moveTo(x, y)
      ..cubicTo(x + w * 0.3, y + k, x + w * 0.7, y - k, x + w, y + k * 0.4);
    s.linie(m, i.isEven ? const Color(0x24000000) : const Color(0x14FFE0B0), s.z.zwischen(0.06, 0.24));
  }
  c.restore();
  s.linie(p, ton(f, -0.7).withValues(alpha: 0.8), 0.16);
}

/// Gebürstetes Blech.
void maleBlech(Stift s, Path p, Color f, {double h = 0.5}) {
  if (h > 0) s.schatten(p, h: h, staerke: 0.6);
  final c = s.c, b = p.getBounds();
  c
    ..save()
    ..clipPath(p)
    ..drawRect(b, Paint()..shader = ui.Gradient.linear(b.topLeft, b.bottomRight, [ton(f, 0.3), f, ton(f, -0.18), ton(f, 0.12), ton(f, -0.3)], const [0, 0.3, 0.55, 0.72, 1]));
  for (var i = 0; i < b.height * 7; i++) {
    final y = s.z.zwischen(b.top, b.bottom), x = s.z.zwischen(b.left - 20, b.right);
    c.drawLine(Offset(x, y), Offset(x + s.z.zwischen(6, 40), y), Paint()..strokeWidth = 0.07..color = i.isEven ? const Color(0x16FFFFFF) : const Color(0x18000000));
  }
  c.restore();
  s
    ..linie(p, ton(f, 0.5).withValues(alpha: 0.6), 0.2)
    ..linie(p, ton(f, -0.7).withValues(alpha: 0.7), 0.08);
}

void maleSchraube(Stift s, Offset m, [double r = 0.85]) {
  s.metall(kreisPfad(m, r), const Color(0xFFB4B8BC), h: 0.2);
  final d = Offset.fromDirection(s.z.zwischen(0, math.pi), r * 0.75);
  s.strich(m - d, m + d, const Color(0xCC1A1A1C), r * 0.24);
}

/// Ein Drehknopf ohne Zeiger; [maleZeigerstrich] dreht sich darüber.
void maleKnauf(Stift s, Offset m, double r, {Color farbe = const Color(0xFF2A2626)}) {
  s.schatten(kreisPfad(m, r), h: r * 0.22, staerke: 0.75);
  s.metall(kreisPfad(m, r * 1.06), const Color(0xFF9DA2A6), h: 0);
  s.kreis(m, r, ton(farbe, -0.3));
  for (var i = 0; i < 40; i++) {
    final d = Offset.fromDirection(i / 40 * 2 * math.pi);
    s.strich(m + d * r * 0.84, m + d * r * 0.985, i.isEven ? const Color(0x40FFFFFF) : const Color(0x99000000), r * 0.06);
  }
  s.koerper(kreisPfad(m, r * 0.8), farbe, h: 0, glanz: 0.3);
  s.metall(kreisPfad(m, r * 0.56), const Color(0xFFC2C6CA), h: 0);
}

void maleZeigerstrich(Canvas c, Offset m, double r, double winkel, {Color farbe = const Color(0xFFC8372D)}) {
  final d = Offset.fromDirection(winkel - math.pi / 2);
  c.drawLine(m + d * r * 0.24, m + d * r * 0.76, Paint()..strokeWidth = r * 0.13..strokeCap = StrokeCap.round..color = farbe);
}

/// Text auf der Zeichenfläche, [hoehe] ist die Schriftgröße in Einheiten. Mit
/// [breite] bricht er um. Liefert die Größe.
Size maleText(Canvas c, String t, Offset ort, double hoehe, Color farbe, {double? breite, String schrift = MSchriftFamilie.ui, FontWeight dick = FontWeight.w600, bool mittig = true, int? zeilen, double zeile = 1.3}) {
  const px = 30.0;
  final k = hoehe / px;
  final p = TextPainter(
    text: TextSpan(text: t, style: TextStyle(fontFamily: schrift, fontSize: px, height: zeile, fontWeight: dick, color: farbe)),
    textDirection: TextDirection.ltr,
    textAlign: mittig ? TextAlign.center : TextAlign.left,
    maxLines: zeilen,
    ellipsis: zeilen == null ? null : '…',
  )..layout(maxWidth: breite == null ? double.infinity : breite / k);
  c
    ..save()
    ..translate(ort.dx, ort.dy)
    ..scale(k);
  p.paint(c, mittig ? Offset(-p.width / 2, -p.height / 2) : Offset.zero);
  c.restore();
  final g = p.size * k;
  p.dispose();
  return g;
}

/// Eine breite Gerätetaste mit Zeichen.
void maleGeraetetaste(Canvas c, Rect r, {required bool gedrueckt, required void Function(Canvas c, Offset m, double k, Paint p) zeichen, Color farbe = const Color(0xFFE9DFC8)}) {
  final s = Stift(c, 3), o = r.shift(Offset(0, gedrueckt ? r.height * 0.09 : 0)), rr = RRect.fromRectAndRadius(o, Radius.circular(r.height * 0.16));
  c.drawRRect(RRect.fromRectAndRadius(r.inflate(0.5), Radius.circular(r.height * 0.2)), Paint()..color = const Color(0xFF0E0C0D));
  s.koerper(Path()..addRRect(rr), gedrueckt ? ton(farbe, -0.22) : farbe, h: gedrueckt ? 0.1 : 0.9, glanz: 0.35);
  c.drawRRect(
    RRect.fromRectAndRadius(Rect.fromLTRB(o.left + 0.5, o.top + 0.4, o.right - 0.5, o.top + o.height * 0.34), Radius.circular(r.height * 0.12)),
    Paint()..color = Color.fromRGBO(255, 255, 255, gedrueckt ? 0.1 : 0.32),
  );
  zeichen(c, o.center, r.height * 0.2, Paint()..color = gedrueckt ? const Color(0xFFB5281E) : const Color(0xFF2A2322));
}

void zeichenSpielen(Canvas c, Offset m, double k, Paint p) => c.drawPath(vieleck([m + Offset(-k * 0.8, -k), m + Offset(k, 0), m + Offset(-k * 0.8, k)]), p);

void zeichenPause(Canvas c, Offset m, double k, Paint p) {
  for (final x in const [-0.5, 0.5]) {
    c.drawRect(Rect.fromCenter(center: m + Offset(x * k, 0), width: k * 0.55, height: k * 2), p);
  }
}

void zeichenVor(Canvas c, Offset m, double k, Paint p) {
  for (final x in const [-0.75, 0.75]) {
    c.drawPath(vieleck([m + Offset((x - 0.6) * k, -k), m + Offset((x + 0.75) * k, 0), m + Offset((x - 0.6) * k, k)]), p);
  }
}

void zeichenZurueck(Canvas c, Offset m, double k, Paint p) {
  c
    ..save()
    ..translate(m.dx, m.dy)
    ..scale(-1, 1);
  zeichenVor(c, Offset.zero, k, p);
  c.restore();
}

/// Bildröhre eines Messgeräts: grünes Glas mit Raster. [inhalt] zeichnet darauf.
void maleSchirm(Canvas c, Rect r, void Function(Canvas c) inhalt, {Color farbe = const Color(0xFF0B2A1C)}) {
  final rr = RRect.fromRectAndRadius(r, Radius.circular(r.shortestSide * 0.13));
  c
    ..drawRRect(rr.inflate(1), Paint()..color = const Color(0xFF17181A))
    ..drawRRect(rr.inflate(1), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.3..color = const Color(0x66FFFFFF))
    ..save()
    ..clipRRect(rr)
    ..drawRect(r, Paint()..shader = ui.Gradient.radial(r.center, r.longestSide * 0.6, [ton(farbe, 0.14), farbe, ton(farbe, -0.6)], const [0, 0.5, 1]));
  final raster = Paint()..strokeWidth = 0.08..color = const Color(0x2E9CFFC8);
  final f = r.width / 10;
  for (var i = 1; i < 10; i++) {
    c.drawLine(Offset(r.left + i * f, r.top), Offset(r.left + i * f, r.bottom), raster);
  }
  for (var y = r.center.dy % f; y < r.bottom; y += f) {
    if (y > r.top) c.drawLine(Offset(r.left, y), Offset(r.right, y), raster);
  }
  inhalt(c);
  c
    ..drawRRect(rr, Paint()..shader = ui.Gradient.linear(r.topLeft, r.center, const [Color(0x2EFFFFFF), Color(0x00FFFFFF)]))
    ..restore();
}

/// Leuchtspur: breiter Schein, dünner heller Kern.
void leuchtspur(Canvas c, Path p, Color f, {double breite = 0.32}) {
  c
    ..drawPath(p, Paint()..style = PaintingStyle.stroke..strokeJoin = StrokeJoin.round..strokeWidth = breite * 3.4..color = f.withValues(alpha: 0.18))
    ..drawPath(p, Paint()..style = PaintingStyle.stroke..strokeJoin = StrokeJoin.round..strokeWidth = breite..color = ton(f, 0.35));
}
