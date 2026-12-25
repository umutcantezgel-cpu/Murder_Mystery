import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Farben von Anselms Schränken: Nussholz, Messing, Elfenbein aus der Knopffabrik.
abstract final class Holz {
  static const tief = Color(0xFF24150C), dunkel = Color(0xFF3B2416), mitte = Color(0xFF5E3B22), hell = Color(0xFF8A5C36), glanz = Color(0xFFB98553);
  static const messing = Color(0xFFD8AE57), messingHell = Color(0xFFF7E0A0), messingTief = Color(0xFF7E5A1C);
  static const bein = Color(0xFFF3EAD6), beinTief = Color(0xFFC9B892), tinte = Color(0xFF2B1D12);
  static const lampeAn = Color(0xFF9BE07A), lampeAus = Color(0xFF3A2A1C), lampeRot = Color(0xFFFF7A5C);
}

/// Nussholz mit Maserung, die längs läuft.
void maleHolz(Canvas c, Rect r, {double radius = 0, int saat = 1, bool quer = false, Color von = Holz.mitte, Color bis = Holz.dunkel}) {
  final z = math.Random(saat);
  c
    ..save()
    ..clipRRect(RRect.fromRectAndRadius(r, Radius.circular(radius)))
    ..drawRect(r, Paint()..shader = ui.Gradient.linear(r.topLeft, r.bottomRight, [Color.lerp(von, Holz.hell, 0.25)!, von, bis], const [0, 0.45, 1]));
  final laenge = quer ? r.width : r.height, breite = quer ? r.height : r.width;
  Offset p(double l, double b) => quer ? Offset(r.left + l, r.top + b) : Offset(r.left + b, r.top + l);
  final strich = Paint()..style = PaintingStyle.stroke;
  for (var b = -4.0; b < breite + 4; b += 3.5 + z.nextDouble() * 6) {
    final w = 1.5 + z.nextDouble() * 4, f = z.nextDouble() * 6;
    final weg = Path()..moveTo(p(0, b).dx, p(0, b).dy);
    for (var l = 0.0; l < laenge; l += laenge / 4) {
      final a = p(l + laenge / 8, b + math.sin(f + l / laenge * 5) * w), e = p(l + laenge / 4, b + math.sin(f + (l + laenge / 4) / laenge * 5) * w * 0.7);
      weg.quadraticBezierTo(a.dx, a.dy, e.dx, e.dy);
    }
    c.drawPath(
      weg,
      strich
        ..strokeWidth = 0.6 + z.nextDouble() * 1.3
        ..color = (z.nextInt(3) == 0 ? Holz.glanz : Holz.tief).withValues(alpha: 0.10 + z.nextDouble() * 0.14),
    );
  }
  c.restore();
}

/// Ein Rahmen, der sich nach innen absenkt: oben hell, unten dunkel, oder umgekehrt.
void maleKante(Canvas c, Rect r, {double radius = 6, double breite = 2, bool versenkt = false}) {
  final hell = versenkt ? const Color(0x99000000) : const Color(0x66FFE2B0), dunkel = versenkt ? const Color(0x40FFE2B0) : const Color(0x99000000);
  c.drawRRect(
    RRect.fromRectAndRadius(r.deflate(breite / 2), Radius.circular(radius)),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = breite
      ..shader = ui.Gradient.linear(r.topLeft, r.bottomRight, [hell, hell.withValues(alpha: 0.05), dunkel], const [0, 0.5, 1]),
  );
}

/// Gebürstetes Messing.
Paint messing(Rect r, {bool matt = false}) => Paint()
  ..shader = ui.Gradient.linear(r.topLeft, r.bottomRight, [matt ? Holz.messing : Holz.messingHell, Holz.messing, Holz.messingTief, Holz.messing], const [0, 0.35, 0.8, 1]);

void maleMessingschild(Canvas c, Rect r, {double radius = 4, bool schrauben = true}) {
  c
    ..drawRRect(RRect.fromRectAndRadius(r.shift(const Offset(0, 1.5)), Radius.circular(radius)), Paint()..color = const Color(0x88000000))
    ..drawRRect(RRect.fromRectAndRadius(r, Radius.circular(radius)), messing(r));
  maleKante(c, r, radius: radius, breite: 1.2);
  if (!schrauben || r.height < 16) return;
  final s = math.min(3.2, r.height * 0.11);
  for (final x in [r.left + s * 2.1, r.right - s * 2.1]) {
    maleSchraube(c, Offset(x, r.center.dy), s);
  }
}

void maleSchraube(Canvas c, Offset o, double radius) {
  c
    ..drawCircle(o, radius, Paint()..shader = ui.Gradient.radial(o - Offset(radius * 0.3, radius * 0.4), radius * 1.4, const [Holz.messingHell, Holz.messingTief]))
    ..drawLine(o - Offset(radius * 0.6, radius * 0.3), o + Offset(radius * 0.6, radius * 0.3), Paint()..color = const Color(0xAA3A2608)..strokeWidth = radius * 0.35);
}

/// Eine kleine Lampe in Messingfassung.
void maleLampe(Canvas c, Offset o, double radius, Color farbe, {bool an = true}) {
  c.drawCircle(o, radius * 1.35, messing(Rect.fromCircle(center: o, radius: radius * 1.35)));
  if (an) c.drawCircle(o, radius * 2.6, Paint()..shader = ui.Gradient.radial(o, radius * 2.6, [farbe.withValues(alpha: 0.5), farbe.withValues(alpha: 0)]));
  c
    ..drawCircle(o, radius, Paint()..shader = ui.Gradient.radial(o - Offset(radius * 0.3, radius * 0.35), radius * 1.3, an ? [Color.lerp(farbe, Colors.white, 0.75)!, farbe, Color.lerp(farbe, Colors.black, 0.25)!] : [const Color(0xFF6B5743), Holz.lampeAus, const Color(0xFF1C120A)], const [0, 0.5, 1]))
    ..drawCircle(o - Offset(radius * 0.35, radius * 0.4), radius * 0.2, Paint()..color = Color.fromRGBO(255, 255, 255, an ? 0.9 : 0.35));
}

/// Ein Stück Schrank als Untergrund.
class Holzflaeche extends CustomPainter {
  const Holzflaeche({this.saat = 1, this.radius = 6, this.versenkt = false, this.quer = false});
  final int saat;
  final double radius;

  /// Ein Fach, das nach hinten geht.
  final bool versenkt, quer;

  @override
  void paint(Canvas c, Size s) {
    final r = Offset.zero & s;
    maleHolz(c, r, radius: radius, saat: saat, quer: quer, von: versenkt ? Holz.dunkel : Holz.mitte, bis: versenkt ? Holz.tief : Holz.dunkel);
    if (versenkt) {
      c.drawRRect(RRect.fromRectAndRadius(r, Radius.circular(radius)), Paint()..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, const [Color(0x99000000), Color(0x22000000), Color(0x00000000)], const [0, 0.12, 1]));
    }
    maleKante(c, r, radius: radius, breite: 2.5, versenkt: versenkt);
  }

  @override
  bool shouldRepaint(Holzflaeche alt) => alt.saat != saat || alt.versenkt != versenkt;
}

/// Malt mit einer Funktion. Für Kleinteile, die sich nur mit [schluessel] ändern.
class Kleinbild extends CustomPainter {
  const Kleinbild(this.male, this.schluessel);
  final void Function(Canvas c, Size s) male;
  final Object schluessel;
  @override
  void paint(Canvas canvas, Size size) => male(canvas, size);
  @override
  bool shouldRepaint(Kleinbild alt) => alt.schluessel != schluessel;
}
