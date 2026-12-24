import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'stift.dart';

/// Das Freibad mit dem Sprungturm, von der Hecke aus gesehen: ein Himmel voller
/// Hitze, ein Turm mit drei Stockwerken und Falken an fünf Plätzen. Das Fernrohr
/// sucht darin, beim Stillhalten sieht man nur die oberste Plattform.
class Zehnerbild {
  static const groesse = Size(240, 135);

  /// Wo ein Falke sitzen kann, wie groß er dort ist und in welcher Ebene.
  static const plaetze = <String, ({Offset ort, double gross, Ebene ebene, bool rechts})>{
    'zehner': (ort: Offset(129, 24), gross: 0.62, ebene: Ebene.mitte, rechts: false),
    'mast': (ort: Offset(204, 37.6), gross: 0.8, ebene: Ebene.nah, rechts: false),
    'dach': (ort: Offset(221, 100), gross: 0.8, ebene: Ebene.nah, rechts: false),
    'wetterhahn': (ort: Offset(38, 30.6), gross: 0.42, ebene: Ebene.fern, rechts: true),
    'pappel': (ort: Offset(77, 47.5), gross: 0.42, ebene: Ebene.fern, rechts: true),
  };

  static const kante = 122.0, plattform = 24.0;

  static void male(Canvas c, Ebene e, {bool himmel = true}) {
    final s = Stift(c, 71 + e.index);
    switch (e) {
      case Ebene.fern:
        if (himmel) _himmel(s);
        _stadt(s);
      case Ebene.mitte:
        _turm(s);
      case Ebene.nah:
        _wiese(s);
    }
  }

  static void _himmel(Stift s) {
    final r = Offset.zero & groesse;
    s.c.drawRect(
      r.inflate(80),
      Paint()..shader = ui.Gradient.linear(const Offset(0, -20), const Offset(0, 112), const [Color(0xFF3C93C9), Color(0xFF8CC9E3), Color(0xFFF3EBCB)], const [0, 0.55, 1]),
    );
    const sonne = Offset(196, 6);
    s.c.drawRect(r.inflate(80), Paint()..shader = ui.Gradient.radial(sonne, 130, const [Color(0x99FFF6D0), Color(0x40FFF6D0), Color(0x12FFF6D0), Color(0x00FFF6D0)], const [0, 0.3, 0.65, 1]));
    s.hauch(sonne, 16, const Color(0xFFFFFDF0));
    for (final (x, y, g) in const [(62.0, 20.0, 1.0), (102.0, 9.0, 0.7), (168.0, 46.0, 0.8), (18.0, 58.0, 0.6)]) {
      for (var i = 0; i < 7; i++) {
        final m = Offset(x + (i - 3) * 4.4 * g, y + s.z.zwischen(-1.2, 1.2) * g);
        s.hauch(m, (5.6 - (i - 3).abs() * 0.9) * g, const Color(0xB8FFFFFF));
      }
    }
  }

  static void _stadt(Stift s) {
    // Hügel im Dunst.
    for (final (y, f) in const [(84.0, Color(0xFF9DBFB4)), (91.0, Color(0xFF7FA98F))]) {
      final p = Path()..moveTo(-60, 150);
      for (var x = -60.0; x <= 300; x += 20) {
        p.lineTo(x, y + math.sin(x / 31 + y) * 4);
      }
      s.c.drawPath(p..lineTo(300, 150)..close(), Paint()..color = f);
    }
    // Dächer.
    for (var i = 0; i < 26; i++) {
      final x = -4.0 + i * 9.6 + s.z.zwischen(-2, 2), b = s.z.zwischen(7, 11), y = s.z.zwischen(93, 99);
      final wand = ton(const Color(0xFFE6D5B4), s.z.zwischen(-0.18, 0.1));
      s
        ..koerper(Path()..addRect(Rect.fromLTRB(x, y, x + b, 112)), wand, h: 0, tief: 0.1)
        ..koerper(vieleck([Offset(x - 0.8, y), Offset(x + b / 2, y - s.z.zwischen(4, 6)), Offset(x + b + 0.8, y)]), ton(const Color(0xFFB2553A), s.z.zwischen(-0.2, 0.12)), h: 0);
      for (var k = 0; k < 2; k++) {
        s.c.drawRect(Rect.fromLTWH(x + 1.6 + k * 3.2, y + 2.6, 1.4, 2), Paint()..color = const Color(0x99405560));
      }
    }
    // Kirchturm mit Wetterhahn.
    s
      ..koerper(Path()..addRect(const Rect.fromLTRB(33, 54, 43, 112)), const Color(0xFFE0CFA9), h: 0)
      ..koerper(vieleck(const [Offset(31.6, 54), Offset(38, 35), Offset(44.4, 54)]), const Color(0xFF5E7F78), h: 0)
      ..strich(const Offset(38, 36), const Offset(38, 30.4), const Color(0xFF4A3B24), 0.5)
      ..koerper(vieleck(const [Offset(34.4, 32.4), Offset(41.8, 32.4), Offset(41, 33.4), Offset(35.2, 33.4)]), const Color(0xFFD7A93C), h: 0)
      ..kreis(const Offset(38, 60.5), 2.8, const Color(0xFFF7F0DC))
      ..linie(kreisPfad(const Offset(38, 60.5), 2.8), const Color(0xFF6A5333), 0.4)
      ..strich(const Offset(38, 60.5), const Offset(38, 58.6), const Color(0xFF3B2A1C), 0.35)
      ..strich(const Offset(38, 60.5), const Offset(36.7, 61.2), const Color(0xFF3B2A1C), 0.35);
    // Drei Pappeln.
    for (final (x, y, b) in const [(70.0, 55.0, 4.2), (77.0, 48.0, 4.6), (84.5, 58.0, 4.0)]) {
      final p = Path()..moveTo(x, y)..cubicTo(x + b * 1.3, y + 18, x + b, 104, x + 0.8, 112)..lineTo(x - 0.8, 112)..cubicTo(x - b, 104, x - b * 1.3, y + 18, x, y)..close();
      s
        ..koerper(p, const Color(0xFF4F7F48), h: 0, glanz: 0.25, tief: 0.35)
        ..koernung(p, 420, const Color(0x8895BE74), const Color(0x88284C2C), r: 0.38);
    }
  }

  static void _turm(Stift s) {
    const weiss = Color(0xFFF2EEE2), grau = Color(0xFFC3C7C2);
    // Zwei Pfeiler, dahinter die Leiter.
    s
      ..koerper(Path()..addRect(const Rect.fromLTRB(152.5, 24, 157, 140)), weiss, h: 0, tief: 0.3)
      ..koerper(Path()..addRect(const Rect.fromLTRB(141, 26, 144.4, 140)), ton(weiss, -0.06), h: 0, tief: 0.3);
    for (final x in const [146.6, 150.8]) {
      s.strich(Offset(x, 19), Offset(x, 140), const Color(0xFF8C979B), 0.5);
    }
    for (var y = 26.0; y < 140; y += 2.3) {
      s.strich(Offset(146.6, y), Offset(150.8, y), const Color(0xFF9FA9AC), 0.36);
    }
    void stock(double y, double links, String zahl) {
      s
        ..koerper(Path()..addRect(Rect.fromLTRB(links, y, 160, y + 2.6)), weiss, h: 0.5, tief: 0.24)
        ..koerper(Path()..addRect(Rect.fromLTRB(links, y, 160, y + 0.5)), const Color(0xFF3D8FA8), h: 0, kante: 0);
      // Geländer: hinten und an der Seite, vorn ist frei.
      for (var x = links + 11; x <= 159.6; x += 5.2) {
        s.strich(Offset(x, y), Offset(x, y - 6.4), grau, 0.42);
      }
      for (final h in const [3.2, 6.4]) {
        s.strich(Offset(links + 11, y - h), Offset(159.6, y - h), grau, 0.42);
      }
      final t = TextPainter(
        text: TextSpan(text: zahl, style: const TextStyle(fontFamily: 'Plakat', fontSize: 6.4, height: 1, color: Color(0xFFC4402F))),
        textDirection: TextDirection.ltr,
      )..layout();
      t.paint(s.c, Offset(154.8 - t.width / 2, y + 6));
      t.dispose();
    }

    stock(plattform, kante, '10');
    stock(52, 126, '7½');
    stock(76, 130, '5');
    // Das Dreimeterbrett daneben.
    s
      ..koerper(Path()..addRect(const Rect.fromLTRB(100, 99, 103, 140)), weiss, h: 0)
      ..koerper(vieleck(const [Offset(84, 97.2), Offset(106, 98), Offset(106, 99.4), Offset(84, 98.2)]), const Color(0xFF3D8FA8), h: 0.4);
    // Die Spuren der Familie: helle Kleckse am Rand, ein paar Federn.
    for (final (x, l) in const [(123.6, 3.4), (125.2, 2.0), (127.0, 4.4), (131.4, 1.8)]) {
      s.strich(Offset(x, plattform + 0.4), Offset(x + 0.1, plattform + l), const Color(0xCCFFFFFF), 0.7);
    }
    // Wasser.
    final w = Rect.fromLTRB(56, 121, 141, 150);
    s.c.drawRect(w, Paint()..shader = ui.Gradient.linear(w.topLeft, w.bottomLeft, const [Color(0xFF7FE0DC), Color(0xFF1E9DAF)]));
    for (var i = 0; i < 40; i++) {
      final o = Offset(s.z.zwischen(58, 138), s.z.zwischen(122, 135));
      s.strich(o, o + Offset(s.z.zwischen(1, 4), 0), const Color(0x88FFFFFF), 0.3);
    }
  }

  static void _wiese(Stift s) {
    // Mast mit Lautsprecher und Wimpeln.
    s
      ..koerper(Path()..addRect(const Rect.fromLTRB(203.1, 40, 204.9, 140)), const Color(0xFF6E7C7E), h: 0.4)
      ..koerper(vieleck(const [Offset(204, 43), Offset(195, 39.6), Offset(195, 48.4), Offset(204, 45)]), const Color(0xFFB9BDB8), h: 0.4)
      ..koerper(ovalPfad(const Offset(195, 44), 2.2, 9), const Color(0xFF3B4346), h: 0)
      ..koerper(eckPfad(const Offset(204, 39), 5, 2.4, 0.8), const Color(0xFF50606A), h: 0.2);
    final leine = Path()..moveTo(204, 50)..quadraticBezierTo(180, 66, 158, 78);
    s.linie(leine, const Color(0xCC5A4A38), 0.3);
    for (final (i, m) in leine.computeMetrics().expand((m) => [for (var k = 1; k < 13; k++) m.getTangentForOffset(m.length * k / 13)!.position]).indexed) {
      final f = const [Color(0xFFC4402F), Color(0xFFF2EEE2), Color(0xFFE39A2D), Color(0xFF3D8FA8)][i % 4];
      s.koerper(vieleck([m, m + const Offset(3, -0.6), m + const Offset(1.4, 3.6)]), f, h: 0.2, kante: 0.05);
    }
    // Dach des Kiosks.
    for (var i = 0; i < 9; i++) {
      final x = 194.0 + i * 6;
      s.koerper(Path()..moveTo(x + 2, 101)..lineTo(x + 8, 101)..lineTo(x + 6, 113)..quadraticBezierTo(x + 3, 116.4, x, 113)..close(), i.isEven ? const Color(0xFFE39A2D) : const Color(0xFFF7F0DC), h: 0.3, kante: 0.06);
    }
    // Viele Leute: Köpfe, Hüte, Sonnenschirme.
    for (var i = 0; i < 74; i++) {
      final m = Offset(s.z.zwischen(-4, 244), 124 + (i / 74) * 9 + s.z.zwischen(-0.6, 0.6)), r = s.z.zwischen(1.5, 2);
      final haut = const [Color(0xFFF0C9A8), Color(0xFFC98D66), Color(0xFF8A5433), Color(0xFFE2AE86)][(s.z.naechste() * 4).floor()], haar = const [Color(0xFF3A2A20), Color(0xFF8D6B3C), Color(0xFFD9B36A), Color(0xFFE9E4DA), Color(0xFF1D1512)][(s.z.naechste() * 5).floor()];
      final hemd = const [Color(0xFFC4402F), Color(0xFF2D6FA8), Color(0xFFE39A2D), Color(0xFFF7F0DC), Color(0xFF4C9A5B), Color(0xFF6D3F72)][(s.z.naechste() * 6).floor()];
      s
        ..koerper(ovalPfad(m + Offset(0, r * 2.4), r * 3.4, r * 3), hemd, h: 0.2)
        ..koerper(kreisPfad(m, r), haut, h: 0)
        ..koerper(Path()..addArc(Rect.fromCircle(center: m - Offset(0, r * 0.14), radius: r * 1.06), math.pi, math.pi)..close(), haar, h: 0, kante: 0.04);
    }
    for (final (x, y, f) in const [(20.0, 116.0, Color(0xFFC4402F)), (58.0, 118.0, Color(0xFFE0B341)), (172.0, 117.0, Color(0xFF2D6FA8))]) {
      s.strich(Offset(x, y), Offset(x, y + 24), const Color(0xFFE9E4DA), 0.7);
      for (var i = 0; i < 6; i++) {
        final a = -11.0 + i * 11 / 3, b = a + 11 / 3;
        s.koerper(Path()..moveTo(x, y - 6.5)..quadraticBezierTo(x + a * 0.8, y - 5, x + a, y)..quadraticBezierTo(x + (a + b) / 2, y + 1.3, x + b, y)..quadraticBezierTo(x + b * 0.8, y - 5, x, y - 6.5)..close(), i.isEven ? f : const Color(0xFFF7F0DC), h: 0, kante: 0.08);
      }
    }
  }

  // --- Die Falken -----------------------------------------------------------------------

  static const _rost = Color(0xFFB66A3A), _creme = Color(0xFFEBCFA2), _braun = Color(0xFF4A2F20), _gelb = Color(0xFFE8B93A);

  /// Ein sitzender Turmfalke mit den Füßen auf [ort], zehn Einheiten hoch. Er schaut
  /// nach links. [duckt] macht ihn klein, [hebt] spreizt die Flügel, [flaum] ist jung.
  static void falke(Canvas c, Offset ort, {double gross = 1, bool rechts = false, double duckt = 0, double hebt = 0, bool flaum = true, double nick = 0}) {
    c
      ..save()
      ..translate(ort.dx, ort.dy)
      ..scale(rechts ? -gross : gross, gross * (1 - 0.2 * duckt));
    final s = Stift(c, 5);
    // Schwanz mit Bändern.
    final schwanz = vieleck(const [Offset(1.6, -3.4), Offset(3.4, -3.2), Offset(5.4, 1.6), Offset(3.7, 2)]);
    s.koerper(schwanz, _rost, h: 0, kante: 0.08);
    c
      ..save()
      ..clipPath(schwanz);
    for (var y = -2.2; y < 2; y += 1.0) {
      s.strich(Offset(1.6, y + 0.4), Offset(6, y - 0.5), _braun, 0.36);
    }
    c.restore();
    if (hebt > 0) _schwinge(s, const Offset(1.4, -6.4), -0.7 - hebt * 0.75, 0.82 * hebt + 0.3, hinten: true);
    // Füße.
    for (final x in const [-0.9, 0.6]) {
      s
        ..strich(Offset(x, -1.6), Offset(x - 0.1, -0.2), _gelb, 0.46)
        ..strich(Offset(x - 0.1, -0.1), Offset(x - 1.0, 0), _gelb, 0.32)
        ..strich(Offset(x - 0.1, -0.1), Offset(x + 0.5, 0), _gelb, 0.32);
    }
    // Rumpf: vorn hell mit dunklen Tropfen, hinten rostbraun.
    final rumpf = Path()
      ..moveTo(-1.2, -8.2)
      ..cubicTo(-3.3, -7, -3.2, -3.4, -1.7, -1.5)
      ..cubicTo(-0.6, -0.5, 1.4, -0.7, 2.4, -2.4)
      ..cubicTo(3.6, -4.6, 2.8, -7.4, 1.2, -8.4)
      ..close();
    s.koerper(rumpf, _creme, h: 0, glanz: 0.3, tief: 0.2, kante: 0.1);
    c
      ..save()
      ..clipPath(rumpf);
    for (var i = 0; i < 26; i++) {
      final m = Offset(-2.7 + (i % 4) * 0.95 + (i ~/ 4).isEven.zahl * 0.45, -7.2 + (i ~/ 4) * 0.92);
      s.strich(m, m + const Offset(0.06, 0.46), _braun, 0.24);
    }
    c.restore();
    if (hebt > 0) {
      _schwinge(s, const Offset(0.7, -6.8), -1.15 - hebt * 0.6, 0.9 * hebt + 0.35);
    } else {
      final fluegel = Path()
        ..moveTo(0.1, -7.8)
        ..cubicTo(2.4, -8.6, 3.6, -6, 3.5, -3.6)
        ..cubicTo(3.6, -1.6, 3.9, -0.2, 4.1, 0.7)
        ..cubicTo(2.6, 0, 0.6, -2.2, 0.1, -4.6)
        ..cubicTo(-0.1, -5.8, -0.1, -7, 0.1, -7.8)
        ..close();
      s.koerper(fluegel, _rost, h: 0.2, glanz: 0.22, tief: 0.4, kante: 0.1);
      c
        ..save()
        ..clipPath(fluegel);
      for (final (x, y) in const [(0.9, -7.0), (1.9, -7.2), (0.8, -5.9), (1.9, -6.0), (2.8, -6.1), (1.2, -4.7), (2.2, -4.8), (3.0, -4.7), (1.8, -3.5), (2.7, -3.5)]) {
        s.kreis(Offset(x, y), 0.26, _braun);
      }
      s
        ..linie(Path()..moveTo(1.5, -2.7)..quadraticBezierTo(2.6, -1.2, 4.1, 0.6), _braun, 0.8)
        ..linie(Path()..moveTo(2.6, -2.8)..quadraticBezierTo(3.1, -1.4, 3.9, -0.3), _braun, 0.7);
      c.restore();
    }
    // Kopf.
    c
      ..save()
      ..translate(-0.7, -8.6 + 0.8 * duckt)
      ..rotate(nick);
    s.koerper(ovalPfad(Offset.zero, 4.1, 3.8), const Color(0xFFC79563), h: 0, glanz: 0.24, tief: 0.2, kante: 0.1);
    for (var i = 0; i < 7; i++) {
      s.strich(Offset(-0.9 + i * 0.42, -1.6 + (i - 3).abs() * 0.08), Offset(-0.7 + i * 0.42, -1.05), _braun, 0.16);
    }
    s
      ..koerper(ovalPfad(const Offset(-1.0, 0.7), 1.7, 1.3), _creme, h: 0, kante: 0)
      ..linie(Path()..moveTo(-1.05, 0.2)..quadraticBezierTo(-1.25, 0.9, -1.0, 1.5), _braun, 0.42)
      // Schnabel mit Haken.
      ..koerper(Path()..moveTo(-1.75, -0.35)..quadraticBezierTo(-2.8, -0.3, -2.75, 0.75)..quadraticBezierTo(-2.3, 0.35, -1.7, 0.4)..close(), const Color(0xFF6E7B86), h: 0, kante: 0.06)
      ..kreis(const Offset(-1.78, -0.1), 0.26, _gelb)
      ..kreis(const Offset(-0.75, -0.25), 0.68, _gelb)
      ..kreis(const Offset(-0.78, -0.22), 0.56, const Color(0xFF17110D))
      ..kreis(const Offset(-0.98, -0.44), 0.17, const Color(0xFFFFFFFF));
    if (flaum) {
      // Reste vom Kinderkleid.
      for (final (x, y, w) in const [(0.3, -1.9, -1.7), (0.9, -1.7, -1.2), (-0.3, -1.9, -2.0), (1.6, -0.9, -0.5), (1.8, 0.0, 0.1)]) {
        s.strich(Offset(x, y), Offset(x + math.cos(w) * 0.62, y + math.sin(w) * 0.62), const Color(0xBBFFFFFF), 0.13);
      }
    }
    c.restore();
    if (flaum && hebt == 0) {
      for (final (x, y, w) in const [(-2.8, -5.2, 2.8), (-2.7, -3.8, 2.6), (-1.6, -1.6, 2.0), (1.9, -8.0, -0.9)]) {
        s.strich(Offset(x, y), Offset(x + math.cos(w) * 0.55, y + math.sin(w) * 0.55), const Color(0xBBFFFFFF), 0.13);
      }
    }
    c.restore();
  }

  /// Ein ausgestreckter Flügel, an der Schulter [o] im Winkel [w].
  static void _schwinge(Stift s, Offset o, double w, double lang, {bool hinten = false}) {
    final f = hinten ? ton(_rost, -0.24) : _rost;
    s.c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(w)
      ..scale(lang, 1);
    for (var i = 7; i >= 0; i--) {
      final a = 0.1 + i * 0.13, l = 9.4 - (i - 1).abs() * 0.75;
      s.koerper(gedreht(ovalPfad(Offset(l / 2, 0), l, 1.5), a), i < 4 ? misch(f, _braun, 0.72) : f, h: 0, kante: 0.08);
    }
    s.koerper(Path()..moveTo(-0.6, -0.8)..quadraticBezierTo(3, -1.8, 6.4, -0.5)..quadraticBezierTo(4.4, 1.8, 1.2, 3.6)..quadraticBezierTo(-0.6, 2, -0.6, -0.8)..close(), f, h: 0.1, kante: 0.08);
    for (final (x, y) in const [(1.0, 0.0), (2.4, -0.4), (3.8, -0.4), (1.6, 1.4), (3.0, 1.0)]) {
      s.kreis(Offset(x, y), 0.26, _braun);
    }
    s.c.restore();
  }

  /// Ein fliegender Falke um [ort], [schlag] von minus eins (unten) bis eins (oben).
  static void flug(Canvas c, Offset ort, {double gross = 1, double schlag = 0, double neigung = 0}) {
    c
      ..save()
      ..translate(ort.dx, ort.dy)
      ..rotate(neigung)
      ..scale(gross);
    final s = Stift(c, 9);
    // Der hintere Flügel, der Schwanz als Fächer, der Rumpf, der vordere Flügel.
    _weit(s, schlag, hinten: true);
    for (var i = -2; i <= 2; i++) {
      final p = gedreht(ovalPfad(const Offset(3.6, 0), 6.2, 1.3), i * 0.13, const Offset(3, 0.2));
      s.koerper(p, i.isEven ? _rost : ton(_rost, 0.1), h: 0, kante: 0.07);
    }
    s.linie(Path()..addArc(Rect.fromCircle(center: const Offset(3, 0.2), radius: 6), -0.3, 0.6), _braun, 0.7);
    s.koerper(Path()..moveTo(-5.4, 0)..cubicTo(-4, -2.2, 1, -1.9, 4.4, 0)..cubicTo(1, 2, -4, 2, -5.4, 0)..close(), _creme, h: 0, glanz: 0.3);
    for (var i = 0; i < 12; i++) {
      s.strich(Offset(-3 + (i % 6) * 0.9, i < 6 ? -0.3 : 0.6), Offset(-2.6 + (i % 6) * 0.9, i < 6 ? -0.3 : 0.6), _braun, 0.22);
    }
    s
      ..koerper(ovalPfad(const Offset(-5.2, -0.4), 3.2, 2.7), const Color(0xFFC79563), h: 0)
      ..koerper(vieleck(const [Offset(-6.6, -0.6), Offset(-7.9, 0.2), Offset(-6.6, 0.3)]), const Color(0xFF6E7B86), h: 0, kante: 0.05)
      ..kreis(const Offset(-5.7, -0.6), 0.44, const Color(0xFF17110D))
      ..kreis(const Offset(-5.85, -0.75), 0.13, const Color(0xFFFFFFFF));
    _weit(s, schlag);
    c.restore();
  }

  static void _weit(Stift s, double schlag, {bool hinten = false}) {
    final h = -9.5 * schlag - (schlag >= 0 ? 2.2 : -1.2), x = hinten ? -1.4 : 0.6, f = hinten ? ton(_rost, -0.2) : _rost;
    final p = Path()
      ..moveTo(x - 2, -0.6)
      ..cubicTo(x - 3.4, h * 0.5 - 1.5, x - 1, h * 0.9 - 1.5, x + 3.6, h * 1.25 - 1)
      ..cubicTo(x + 2.8, h * 0.8, x + 3, h * 0.4, x + 2.6, 0.4)
      ..close();
    s.koerper(p, f, h: 0, kante: 0.09);
    s.c
      ..save()
      ..clipPath(p);
    s.linie(Path()..moveTo(x + 3.8, h * 1.28 - 1)..cubicTo(x + 1.6, h * 1.05, x + 1.8, h * 0.7, x + 2.9, h * 0.36), _braun, 1.9);
    for (final (a, b) in const [(-0.9, 0.3), (0.2, 0.42), (-0.6, 0.56), (0.9, 0.66), (0.3, 0.8)]) {
      s.kreis(Offset(x + a, h * b - 0.8), 0.27, _braun);
    }
    s.c.restore();
  }
}

/// Wie weit etwas weg ist, vom Fernrohr aus.
enum Ebene {
  fern(0.92),
  mitte(0.5),
  nah(0.1);

  const Ebene(this.weite);

  /// So muss man scharf stellen, um es zu sehen.
  final double weite;
}

extension on bool {
  double get zahl => this ? 1 : 0;
}
