import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'fundstuecke.dart';
import 'stift.dart';

/// Was viele anfassen, groß und von vorn: darauf sucht man Fingerabdrücke.
/// Gemalt um den Nullpunkt, etwa 40 Einheiten hoch.
final Map<String, Fundstueck> griffstuecke = {
  'trinkglas': Fundstueck(28, 38, (s) {
    const f = Color(0xFFA9C4CC);
    final p = Path()
      ..moveTo(-13, -18)
      ..lineTo(13, -18)
      ..lineTo(10, 16)
      ..quadraticBezierTo(0, 20.5, -10, 16)
      ..close();
    s.glas(p, f, h: 1.4, dichte: 0.34);
    s.glas(ovalPfad(const Offset(0, -18), 26, 5), f, h: 0, dichte: 0.3);
    // Dicker Boden, Glanzstreifen, ein Rest Wasser.
    s.glas(vieleck(const [Offset(-10.4, 12), Offset(10.4, 12), Offset(10, 16), Offset(6, 17.7), Offset(0, 18.3), Offset(-6, 17.7), Offset(-10, 16)]), ton(f, 0.3), h: 0, dichte: 0.5);
    s.glas(ovalPfad(const Offset(0, 7), 22, 3.4), const Color(0xFFBFDDE4), h: 0, dichte: 0.35);
    for (final (x, b) in const [(-9.6, 1.5), (-7.2, 0.5), (9.4, 0.7)]) {
      s.linie(Path()..moveTo(x, -14)..lineTo(x * 0.84, 10), const Color(0x66FFFFFF), b);
    }
  }),
  // Arzneiflasche: braunes Glas, Korken, Schild mit grünem Kreuz.
  'flasche': Fundstueck(26, 42, (s) {
    final f = s.wahl(const Color(0xFF7A4A22));
    s.koerper(eckPfad(const Offset(0, -18.6), 6, 4.6, 0.8), const Color(0xFFC29A66), h: 0.8);
    final p = Path()
      ..moveTo(-4, -16)
      ..lineTo(4, -16)
      ..lineTo(4, -11.4)
      ..cubicTo(5, -8.6, 12.4, -8.8, 12.4, -3)
      ..lineTo(12.4, 18)
      ..quadraticBezierTo(12.4, 20.6, 9.8, 20.6)
      ..lineTo(-9.8, 20.6)
      ..quadraticBezierTo(-12.4, 20.6, -12.4, 18)
      ..lineTo(-12.4, -3)
      ..cubicTo(-12.4, -8.8, -5, -8.6, -4, -11.4)
      ..close();
    s.koerper(p, f, h: 1.4, glanz: 0.26, tief: 0.42);
    s.koerper(eckPfad(const Offset(0, -15.6), 10.4, 2.4, 0.9), ton(f, 0.16), h: 0.3);
    s.linie(Path()..moveTo(-9.8, -2)..lineTo(-9.8, 17), const Color(0x59FFFFFF), 1.4);
    s.linie(Path()..moveTo(10, -1)..lineTo(10, 16), const Color(0x2EFFFFFF), 0.7);
    s.papier(eckPfad(const Offset(0, 11), 17, 11, 0.2), const Color(0xFFEFE7D2), h: 0.12, fasern: 40);
    s.linie(eckPfad(const Offset(0, 11), 15.2, 9.2, 0.2), const Color(0x993F6B4A), 0.22);
    s.koerper(Path()..addRect(Rect.fromCenter(center: const Offset(0, 11), width: 1.7, height: 5.2))..addRect(Rect.fromCenter(center: const Offset(0, 11), width: 5.2, height: 1.7)), const Color(0xFF3F7A50), h: 0, kante: 0);
  }),
  'tuerklinke': Fundstueck(46, 44, (s) {
    final f = s.wahl(const Color(0xFFC79A3F));
    // Türblatt mit Füllung.
    s.koerper(eckPfad(Offset.zero, 46, 44), const Color(0xFF5B3520), h: 0, glanz: 0.08, tief: 0.2);
    for (var i = 0; i < 26; i++) {
      final x = s.z.zwischen(-22, 22);
      s.linie(Path()..moveTo(x, -22)..cubicTo(x + s.z.zwischen(-1, 1), -8, x + s.z.zwischen(-1.4, 1.4), 8, x + s.z.zwischen(-1, 1), 22), const Color(0x2A1C0C04), s.z.zwischen(0.1, 0.35));
    }
    for (final (x, farbe, breite) in const [(3.0, Color(0x66200E05), 0.9), (3.8, Color(0x33FFD9A8), 0.4)]) {
      s.linie(Path()..moveTo(x, -22)..lineTo(x, 22), farbe, breite, rund: false);
    }
    s.metall(eckPfad(const Offset(-13, 0), 9.5, 37, 2.6), f, h: 0.8);
    s.linie(eckPfad(const Offset(-13, 0), 7.6, 35, 2), ton(f, -0.4), 0.25);
    for (final y in const [-15.6, 15.6]) {
      s.metall(kreisPfad(Offset(-13, y), 1.1), ton(f, 0.1), h: 0.15);
      s.strich(Offset(-13.7, y - 0.3), Offset(-12.3, y + 0.3), ton(f, -0.65), 0.25);
    }
    s.kreis(const Offset(-13, 7.6), 1.5, const Color(0xFF120A06));
    s.koerper(vieleck(const [Offset(-13.8, 8), Offset(-12.2, 8), Offset(-11.6, 12.4), Offset(-14.4, 12.4)]), const Color(0xFF120A06), h: 0, kante: 0);
    final g = Path()
      ..moveTo(-16.4, -9)
      ..cubicTo(-15.6, -12, -9, -11.4, -4, -10.8)
      ..cubicTo(4, -10, 9, -11.6, 14, -10.6)
      ..cubicTo(18.4, -9.6, 18, -4.8, 14.2, -4.6)
      ..cubicTo(8, -4.4, 2, -3.6, -4, -3.8)
      ..cubicTo(-9, -4, -15.4, -2.4, -16.4, -6)
      ..close();
    s.metall(g, f, h: 2);
    s.metall(kreisPfad(const Offset(-13, -7.4), 3.9), f, h: 0.4);
    s.kreis(const Offset(-13.8, -8.4), 0.9, const Color(0x99FFFFFF));
  }),
  'telefon': Fundstueck(44, 40, (s) {
    final f = s.wahl(const Color(0xFF23211F));
    final p = Path()
      ..moveTo(-15, -8)
      ..cubicTo(-9, -11, 9, -11, 15, -8)
      ..cubicTo(17, 2, 20, 10, 20.5, 16)
      ..quadraticBezierTo(20.5, 19, 17, 19)
      ..lineTo(-17, 19)
      ..quadraticBezierTo(-20.5, 19, -20.5, 16)
      ..cubicTo(-20, 10, -17, 2, -15, -8)
      ..close();
    s.koerper(p, f, h: 1.6, glanz: 0.3);
    // Wählscheibe mit Löchern.
    s.metall(kreisPfad(const Offset(0, 6), 10), const Color(0xFFB8B4AC), h: 0.4);
    s.koerper(kreisPfad(const Offset(0, 6), 8.8), const Color(0xFFEDE6D6), h: 0);
    for (var i = 0; i < 10; i++) {
      final w = -math.pi * 0.42 + i * math.pi * 1.62 / 9;
      s.koerper(kreisPfad(const Offset(0, 6) + Offset(math.cos(w), math.sin(w)) * 6.5, 1.45), ton(f, 0.1), h: 0, glanz: 0, tief: 0.4);
    }
    s.metall(kreisPfad(const Offset(0, 6), 3.2), const Color(0xFFC79A3F), h: 0.2);
    // Hörer.
    final h = Path()
      ..moveTo(-20, -9.5)
      ..cubicTo(-22.5, -15, -19, -20, -13, -18.4)
      ..cubicTo(-5, -16.6, 5, -16.6, 13, -18.4)
      ..cubicTo(19, -20, 22.5, -15, 20, -9.5)
      ..cubicTo(17, -7.6, 12.6, -8.4, 12, -11)
      ..cubicTo(5, -12.6, -5, -12.6, -12, -11)
      ..cubicTo(-12.6, -8.4, -17, -7.6, -20, -9.5)
      ..close();
    s.koerper(h, ton(f, 0.05), h: 1.5, glanz: 0.36);
    s.linie(Path()..moveTo(-12, -16.9)..cubicTo(-5, -15.2, 5, -15.2, 12, -16.9), const Color(0x66FFFFFF), 0.6);
  }),
  'fenster': Fundstueck(42, 44, (s) {
    final f = s.wahl(const Color(0xFFE5DECF));
    s.koerper(eckPfad(Offset.zero, 42, 44), f, h: 1);
    for (final o in const [Offset(-9.7, -10.2), Offset(9.7, -10.2), Offset(-9.7, 10.2), Offset(9.7, 10.2)]) {
      final r = Rect.fromCenter(center: o, width: 17.4, height: 18.4);
      s.c.drawRect(r, Paint()..shader = const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF3C5470), Color(0xFF1B2638), Color(0xFF2B3A50)]).createShader(r));
      s.c
        ..save()
        ..clipRect(r);
      s.linie(Path()..moveTo(r.left - 2, r.bottom - 3)..lineTo(r.right - 5, r.top - 2), const Color(0x24FFFFFF), 3.4);
      s.linie(Path()..moveTo(r.left + 5, r.bottom + 2)..lineTo(r.right + 1, r.top + 4), const Color(0x18FFFFFF), 1.2);
      s.c.restore();
      s.linie(Path()..addRect(r), const Color(0x99403626), 0.35);
      s.linie(Path()..addRect(r.inflate(0.5)), const Color(0x66FFFFFF), 0.25);
    }
    s.metall(eckPfad(const Offset(0, 3), 1.8, 7.4, 0.8), const Color(0xFFC79A3F), h: 0.7);
    s.metall(kreisPfad(const Offset(0, 0), 1.5), const Color(0xFFC79A3F), h: 0.3);
  }),
  'kassette': Fundstueck(46, 34, (s) {
    final f = s.wahl(const Color(0xFF4A5560));
    s.koerper(eckPfad(const Offset(0, 1.5), 46, 31, 1.6), f, h: 1.6, glanz: 0.24);
    s.koerper(eckPfad(const Offset(0, -9), 47, 10.5, 1.8), ton(f, 0.08), h: 0.7, glanz: 0.3);
    s.linie(Path()..moveTo(-23, -3.6)..lineTo(23, -3.6), const Color(0x99101418), 0.4);
    for (final x in const [-21.0, 21.0]) {
      for (final y in const [-12.0, -6.0, 1.0, 14.6]) {
        s.metall(kreisPfad(Offset(x, y), 0.7), ton(f, 0.3), h: 0.15);
      }
    }
    // Tragegriff und Schloss.
    s.strang(Path()..moveTo(-7, -9.6)..cubicTo(-7, -15.6, 7, -15.6, 7, -9.6), const Color(0xFFB9BDC2), 1.5, h: 0.9);
    s.metall(eckPfad(const Offset(0, 1), 7.6, 9.4, 1.6), const Color(0xFFC79A3F), h: 0.5);
    s.kreis(const Offset(0, 0), 1.1, const Color(0xFF120C06));
    s.koerper(vieleck(const [Offset(-0.5, 0.4), Offset(0.5, 0.4), Offset(0.9, 3.6), Offset(-0.9, 3.6)]), const Color(0xFF120C06), h: 0, kante: 0);
    s.linie(Path()..moveTo(-20, 13)..lineTo(-8, 11.6), const Color(0x33FFFFFF), 0.2);
    s.linie(Path()..moveTo(9, 6)..lineTo(17, 3.4), const Color(0x33FFFFFF), 0.16);
  }),
};
