import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../l10n/lookup.dart';
import '../../stil/schriften.dart';
import 'pinsel.dart';
import 'winter.dart';

/// Die Kammerspiele am Markt, von außen und im Foyer. Maße wie überall: Ein Mensch ist 26 hoch.
abstract final class Theater {
  static Offset _zeiger(double teil) => Offset(math.sin(teil * 2 * math.pi), -math.cos(teil * 2 * math.pi));

  /// Das kleine Theater am Markt: Glühbirnen, eine Uhr, zwei Schaukästen. [uhr] ist die Zeit in Stunden.
  static void kammerspiele(Canvas c, L l, double x, double t, {double uhr = 7 + 1 / 3}) {
    const wand = Color(0xFF6E3A44), hell = Color(0xFF8C4C54), gold = Color(0xFFD7AE5C);
    c
      ..drawRect(Rect.fromLTRB(x - 27, -47, x + 27, 1), Paint()..color = wand)
      ..drawRect(Rect.fromLTRB(x - 27, -8, x + 27, 1), Paint()..color = const Color(0xFF4E2A34))
      ..drawPath(Path()..moveTo(x - 27, -47)..quadraticBezierTo(x - 14, -49, x - 11, -57)..quadraticBezierTo(x, -64, x + 11, -57)..quadraticBezierTo(x + 14, -49, x + 27, -47)..close(), Paint()..color = hell)
      ..drawPath(Path()..moveTo(x - 28, -46.4)..quadraticBezierTo(x - 14.6, -49.4, x - 11.6, -57.6)..quadraticBezierTo(x, -65.6, x + 11.6, -57.6)..quadraticBezierTo(x + 14.6, -49.4, x + 28, -46.4)..lineTo(x + 28, -47.8)..quadraticBezierTo(x + 16, -50.4, x + 12.8, -59)..quadraticBezierTo(x, -67.4, x - 12.8, -59)..quadraticBezierTo(x - 16, -50.4, x - 28, -47.8)..close(), Paint()..color = Winter.weiss)
      ..drawCircle(Offset(x, -54.6), 4, Paint()..color = const Color(0xFFFFE9B8))
      ..drawCircle(Offset(x, -54.6), 4, strich(gold, 0.7))
      ..drawLine(Offset(x, -54.6), Offset(x, -54.6) + _zeiger(uhr / 12) * 2, strich(const Color(0xFF2A2024), 0.6))
      ..drawLine(Offset(x, -54.6), Offset(x, -54.6) + _zeiger(uhr % 1) * 3, strich(const Color(0xFF2A2024), 0.45));
    for (final f in const [-20.0, 20.0]) {
      c
        ..drawRRect(RRect.fromLTRBAndCorners(x + f - 3, -44, x + f + 3, -36, topLeft: const Radius.circular(3), topRight: const Radius.circular(3)), Paint()..color = const Color(0xFFFFCE7E))
        ..drawRect(Rect.fromLTRB(x + f - 0.3, -44, x + f + 0.3, -36), Paint()..color = wand);
    }
    // Das Vordach mit Glühbirnen, die reihum blinken.
    c
      ..drawRect(Rect.fromLTRB(x - 22, -37, x + 22, -30), Paint()..color = const Color(0xFFF1E6D2))
      ..drawRect(Rect.fromLTRB(x - 22.6, -38.2, x + 22.6, -36.6), Paint()..color = Winter.weiss)
      ..drawRect(Rect.fromLTRB(x - 22, -30.6, x + 22, -29.6), Paint()..color = gold);
    schreibe(c, l.ankunft_g7_haus, Offset(x, -33.4), gross: 4.4, farbe: const Color(0xFFA3363C), stil: const TextStyle(fontFamily: MSchriftFamilie.titel, height: 1.05), breite: 60);
    for (var i = 0; i < 15; i++) {
      final an = (t * 5 + i) % 4 < 2.6;
      c.drawCircle(Offset(x - 21 + i * 3, -28.8), 0.75, Paint()..color = an ? const Color(0xFFFFF0B8) : const Color(0xFFB98A4A));
    }
    schein(c, Offset(x, -22), 34, const Color(0xFFFFD489), 0.42);
    // Tür und die Kästen daneben.
    c
      ..drawRect(Rect.fromLTRB(x - 6.6, -27.4, x + 6.6, 0), Paint()..color = gold)
      ..drawRect(Rect.fromLTRB(x - 5.6, -26.4, x + 5.6, 0), Paint()..color = const Color(0xFFFFD78C))
      ..drawRect(Rect.fromLTRB(x + 3.6, -26.4, x + 5.6, 0), Paint()..color = const Color(0xFF5A2A30))
      ..drawRect(Rect.fromLTRB(x - 5.6, -26.4, x - 4, 0), Paint()..color = const Color(0xFF5A2A30));
    for (final dx in const [-16.0, 16.0]) {
      final r = Rect.fromLTRB(x + dx - 5.6, -24, x + dx + 5.6, -8.4);
      c
        ..drawRect(r.inflate(0.9), Paint()..color = gold)
        ..drawRect(r, Paint()..color = const Color(0xFF2A3C54))
        ..drawRect(r.deflate(1), Paint()..color = const Color(0xFFF0DDB0))
        ..drawCircle(Offset(x + dx, -18.6), 2.8, Paint()..color = const Color(0xFFA3363C))
        ..drawRect(Rect.fromLTRB(x + dx - 3.4, -13.6, x + dx + 3.4, -12.8), Paint()..color = const Color(0xFF2A2024))
        ..drawRect(Rect.fromLTRB(x + dx - 2.4, -11.8, x + dx + 2.4, -11.3), Paint()..color = const Color(0x992A2024))
        ..drawRect(Rect.fromLTRB(r.left - 1, r.top - 1.8, r.right + 1, r.top - 0.6), Paint()..color = Winter.weiss);
    }
  }

  /// Das Foyer: weinrote Wand, goldene Leisten, Girlanden. [weg] verschiebt es nach links.
  static void foyer(Canvas c, Buehne b, double t, {double weg = 0, bool fest = true}) {
    const gold = Color(0xFFC79A4C);
    verlauf(c, Rect.fromLTRB(-60, -b.hoch - 1, b.breit + 60, 1), const [Color(0xFF4A1F2E), Color(0xFF7E3444)]);
    for (var x = -weg % 30 - 90; x < b.breit + 60; x += 30) {
      c
        ..drawRect(Rect.fromLTRB(x, -b.hoch - 1, x + 3.4, 0), Paint()..color = const Color(0xFFA9803E))
        ..drawRect(Rect.fromLTRB(x + 0.6, -b.hoch - 1, x + 1.4, 0), Paint()..color = const Color(0xFFE3BE6A))
        ..drawRect(Rect.fromLTRB(x + 6.4, -45, x + 27, -19), strich(gold, 0.45))
        ..drawRect(Rect.fromLTRB(x + 6.4, -14.6, x + 27, -3), strich(gold, 0.45));
    }
    c
      ..drawRect(Rect.fromLTRB(-60, -17.4, b.breit + 60, -16.2), Paint()..color = gold)
      ..drawRect(Rect.fromLTRB(-60, -1.6, b.breit + 60, 0.6), Paint()..color = const Color(0xFF3A1622));
    // Der Teppich.
    verlauf(c, Rect.fromLTRB(-60, 0, b.breit + 60, b.tief + 1), const [Color(0xFFA3363C), Color(0xFF5E1F2A), Color(0xFF1D0B12)], const [0, 0.35, 1]);
    if (!fest) return;
    // Girlanden in Bögen, dazwischen Lämpchen.
    const bunt = [Color(0xFFE2756C), Color(0xFFFFD35C), Color(0xFF8EC3DC), Color(0xFF8CC08A), Color(0xFFD6437F)];
    for (var i = (weg / 26).floor() - 3; i * 26 - weg < b.breit + 60; i++) {
      final x = i * 26 - weg, y = -math.min(b.hoch - 6, 57.0);
      c.drawPath(Path()..moveTo(x, y)..quadraticBezierTo(x + 13, y + 11, x + 26, y), strich(const Color(0xFF2A1018), 0.3));
      for (var k = 1; k < 8; k++) {
        final v = k / 8, p = Offset(x + 26 * v, y + 22 * v * (1 - v));
        k.isEven
            ? c.drawPath(Path()..moveTo(p.dx - 1.5, p.dy)..lineTo(p.dx + 1.5, p.dy)..lineTo(p.dx + 0.4 * math.sin(t * 1.6 + i + k), p.dy + 3.2)..close(), Paint()..color = bunt[(i + k) % 5])
            : c.drawCircle(p, 0.7, Paint()..color = (t * 3 + i + k) % 3 < 2 ? const Color(0xFFFFF0B8) : const Color(0xFFB98A4A));
      }
    }
  }

  /// Papierschlangen und Konfetti, die durch das Bild fallen.
  static void konfetti(Canvas c, Buehne b, double t, {int zahl = 40}) {
    const bunt = [Color(0xFFE2756C), Color(0xFFFFD35C), Color(0xFF8EC3DC), Color(0xFF8CC08A), Color(0xFFD6437F)];
    for (var i = 0; i < zahl; i++) {
      final h = b.hoch + 6, y = -b.hoch - 3 + (wuerfel(i) * h + t * (3 + 3 * wuerfel(i + 9))) % h, x = wuerfel(i + 40) * b.breit + 2 * math.sin(t * 1.4 + i);
      c
        ..save()
        ..translate(x, y)
        ..rotate(t * 1.8 + i)
        ..drawRect(Rect.fromCenter(center: Offset.zero, width: 1.4, height: 0.8), Paint()..color = bunt[i % 5])
        ..restore();
    }
  }
}
