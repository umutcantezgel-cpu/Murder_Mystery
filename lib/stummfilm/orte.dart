import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../stil/stil.dart';

/// Wo im Lichtspielhaus geredet wird. Gemalt auf 400 × 260, unten stehen die Leute.
enum Ort { strasse, kassa, saal, kabine, dahinter, leuchttisch }

/// Der Kinosaal und seine Nebenräume aus Buntpapier.
class Ortsbild extends CustomPainter {
  const Ortsbild(this.ort);
  final Ort ort;

  static const _g = Size(400, 260);

  @override
  void paint(Canvas c, Size g) {
    c.save();
    c.clipRect(Offset.zero & g);
    final m = math.max(g.width / _g.width, g.height / _g.height);
    c.translate((g.width - _g.width * m) / 2, (g.height - _g.height * m) * 0.42);
    c.scale(m);
    switch (ort) {
      case Ort.strasse:
        _strasse(c);
      case Ort.kassa:
        _kassa(c);
      case Ort.saal:
        _saal(c);
      case Ort.kabine:
        _kabine(c);
      case Ort.dahinter:
        _dahinter(c);
      case Ort.leuchttisch:
        _leuchttisch(c);
    }
    c.restore();
  }

  static void _r(Canvas c, double l, double o, double b, double h, Color f, {double r = 0, bool schatten = false}) {
    final x = RRect.fromRectAndRadius(Rect.fromLTWH(l, o, b, h), Radius.circular(r));
    if (schatten) c.drawRRect(x.shift(const Offset(2, 3)), Paint()..color = const Color(0x55100604));
    c.drawRRect(x, Paint()..color = f);
  }

  static void _k(Canvas c, double x, double y, double r, Color f) => c.drawCircle(Offset(x, y), r, Paint()..color = f);

  static void _p(Canvas c, List<double> p, Color f, {bool schatten = false}) {
    final w = Path()..moveTo(p[0], p[1]);
    for (var i = 2; i < p.length; i += 2) {
      w.lineTo(p[i], p[i + 1]);
    }
    w.close();
    if (schatten) c.drawPath(w.shift(const Offset(2, 3)), Paint()..color = const Color(0x55100604));
    c.drawPath(w, Paint()..color = f);
  }

  static void _schein(Canvas c, double x, double y, double r, Color f) =>
      c.drawCircle(Offset(x, y), r, Paint()..shader = RadialGradient(colors: [f, f.withValues(alpha: 0)]).createShader(Rect.fromCircle(center: Offset(x, y), radius: r)));

  static void _schrift(Canvas c, String t, double x, double y, double g, Color f, {double weit = 1, String? art}) {
    final p = TextPainter(text: TextSpan(text: t, style: TextStyle(fontFamily: art ?? MRohSchrift.anzeige, fontSize: g, height: 1, letterSpacing: weit, fontWeight: FontWeight.w800, color: f)), textDirection: TextDirection.ltr, textAlign: TextAlign.center)..layout();
    p.paint(c, Offset(x - p.width / 2, y - p.height / 2));
  }

  /// Ein Filmplakat mit einem Scherenschnitt darauf.
  static void _plakat(Canvas c, double x, double y, double b, Color f, int was) {
    final h = b * 1.42;
    _r(c, x - 2, y - 2, b + 4, h + 4, const Color(0xFFC9923C), schatten: true);
    _r(c, x, y, b, h, f);
    c.save();
    c.translate(x + b / 2, y + h * 0.52);
    c.scale(b / 40);
    const s = Color(0xFF170B09);
    switch (was) {
      case 0: // Eine Nachtigall auf dem Ast vor dem Mond
        _k(c, 0, -6, 13, const Color(0xFFF7E2A6));
        c.drawPath(
            Path()
              ..moveTo(-9, 2)
              ..quadraticBezierTo(-6, -12, 4, -11)
              ..quadraticBezierTo(8, -14, 11, -10)
              ..lineTo(16, -9)
              ..lineTo(10, -7)
              ..quadraticBezierTo(8, 3, -2, 4)
              ..lineTo(-14, 9)
              ..close(),
            Paint()..color = s);
        _r(c, -19, 4, 38, 2, s);
      case 1: // Zwei im Tanz
        _k(c, -4, -12, 3.6, s);
        _k(c, 5, -13, 3.6, s);
        _p(c, [-7, -8, 0, -8, 2, 14, -12, 14], s);
        _p(c, [2, -9, 9, -9, 8, 14, 4, 14], s);
      default: // Eine Lokomotive
        _r(c, -14, -8, 20, 10, s, r: 2);
        _r(c, 4, -14, 10, 16, s);
        _r(c, -11, -15, 4, 8, s);
        for (final k in const [-9.0, 0.0, 9.0]) {
          _k(c, k, 4, 4, s);
        }
        _schein(c, -10, -20, 9, const Color(0x99FFFFFF));
    }
    c.restore();
    _r(c, x + b * 0.12, y + h * 0.83, b * 0.76, h * 0.05, const Color(0xFFF7E9CF));
    _r(c, x + b * 0.24, y + h * 0.91, b * 0.52, h * 0.03, const Color(0xFFF7E9CF));
  }

  static void _strasse(Canvas c) {
    c.drawRect(Offset.zero & _g, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF16203A), Color(0xFF38406A)]).createShader(Offset.zero & _g));
    final z = math.Random(3);
    for (var i = 0; i < 40; i++) {
      _k(c, z.nextDouble() * 400, z.nextDouble() * 90, 0.5 + z.nextDouble() * 0.7, const Color(0x99FFF3D0));
    }
    _schein(c, 60, 44, 46, const Color(0x55FFF0C0));
    _k(c, 60, 44, 15, const Color(0xFFF7E9C2));
    // Nachbarhäuser.
    _r(c, -10, 66, 92, 180, const Color(0xFF231E3C));
    _r(c, 322, 52, 92, 200, const Color(0xFF231E3C));
    for (final (x, y, an) in const [(8.0, 84.0, true), (34.0, 84.0, false), (58.0, 84.0, false), (8.0, 118.0, false), (34.0, 118.0, true), (58.0, 118.0, false), (340.0, 74.0, false), (368.0, 74.0, true), (340.0, 110.0, true), (368.0, 110.0, false)]) {
      _r(c, x, y, 14, 20, an ? const Color(0xFFF0B858) : const Color(0xFF15122A));
    }
    // Das Kino.
    _r(c, 74, 40, 252, 220, const Color(0xFF6E2A24), schatten: true);
    _p(c, [74, 40, 110, 40, 122, 18, 278, 18, 290, 40, 326, 40, 326, 48, 74, 48], const Color(0xFF8E3A30));
    for (var i = 0; i < 6; i++) {
      _r(c, 90 + i * 40.0, 52, 6, 80, const Color(0xFF8E3A30));
    }
    // Neonschrift auf dem Vordach.
    _schein(c, 200, 82, 130, const Color(0x44FF8A50));
    _r(c, 96, 60, 208, 38, const Color(0xFF1A0D14), r: 5, schatten: true);
    _schrift(c, 'MONDSCHEIN', 203, 73, 22, const Color(0xFFFFC27A), weit: 4);
    _schrift(c, 'LICHTSPIELE', 202, 90, 9.5, const Color(0xFFFF8E6A), weit: 6);
    for (var i = 0; i < 20; i++) {
      _k(c, 98.0 + i * 10.7, 104, 2.4, const Color(0xFFFFE9A8));
    }
    _p(c, [80, 100, 320, 100, 334, 118, 66, 118], const Color(0xFF3A1612), schatten: true);
    for (var i = 0; i < 24; i++) {
      _k(c, 72.0 + i * 11.2, 115, 1.8, const Color(0xFFFFE9A8));
    }
    // Eingang mit Licht.
    _r(c, 146, 126, 108, 134, const Color(0xFFF2B65A));
    c.drawRect(const Rect.fromLTWH(146, 126, 108, 134), Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x00FFFFFF), Color(0x66A83A1A)]).createShader(const Rect.fromLTWH(146, 126, 108, 134)));
    for (final x in const [146.0, 181.0, 216.0, 251.0]) {
      _r(c, x, 126, 4, 134, const Color(0xFF3A1612));
    }
    _r(c, 146, 156, 108, 3, const Color(0xFF3A1612));
    _plakat(c, 94, 134, 40, const Color(0xFF3E6A72), 0);
    _plakat(c, 266, 134, 40, const Color(0xFFB4553A), 1);
    // Nasses Pflaster.
    _r(c, 0, 226, 400, 40, const Color(0xFF1C1A30));
    _p(c, [150, 226, 250, 226, 300, 262, 100, 262], const Color(0x66F2B65A));
    // Laterne.
    _schein(c, 36, 134, 50, const Color(0x66FFE2A0));
    _r(c, 34, 138, 4, 96, const Color(0xFF0E0B1A));
    _p(c, [28, 120, 44, 120, 41, 140, 31, 140], const Color(0xFFFFE9B0));
    _p(c, [26, 120, 36, 111, 46, 120], const Color(0xFF0E0B1A));
  }

  static void _tapete(Canvas c, Color grund, Color muster) {
    c.drawRect(Offset.zero & _g, Paint()..color = grund);
    final p = Paint()
      ..color = muster
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    for (var y = 0, i = 0; y < 260; y += 17, i++) {
      for (var x = i.isEven ? 0.0 : 17.0; x < 420; x += 34) {
        for (final k in const [15.0, 10.0, 5.0]) {
          c.drawArc(Rect.fromCircle(center: Offset(x, y + 17.0), radius: k), math.pi, math.pi, false, p);
        }
      }
    }
  }

  static void _kassa(Canvas c) {
    _tapete(c, const Color(0xFF7E2C26), const Color(0x44F2B65A));
    _schein(c, 200, 60, 190, const Color(0x55FFD88A));
    _r(c, 0, 186, 400, 80, const Color(0xFF4A1A16));
    _r(c, 0, 183, 400, 5, const Color(0xFFC9923C));
    _plakat(c, 24, 48, 66, const Color(0xFF2F5F66), 0);
    _plakat(c, 310, 48, 66, const Color(0xFFC77B2E), 2);
    // Das Kassenhäuschen.
    _p(c, [128, 40, 272, 40, 286, 58, 114, 58], const Color(0xFF3A1612), schatten: true);
    _r(c, 122, 58, 156, 210, const Color(0xFF5A2A1A), schatten: true);
    _r(c, 134, 72, 132, 78, const Color(0xFFF7D28A));
    _schein(c, 200, 96, 66, const Color(0x88FFFFFF));
    c.drawArc(const Rect.fromLTWH(170, 118, 60, 60), math.pi, math.pi, true, Paint()..color = const Color(0xFF5A2A1A));
    for (final x in const [166.0, 200.0, 234.0]) {
      _r(c, x - 1.5, 72, 3, 78, const Color(0xFFC9923C));
    }
    _r(c, 116, 148, 168, 10, const Color(0xFFC9923C), r: 2, schatten: true);
    _schrift(c, 'KASSA', 200, 49.5, 13, const Color(0xFFFFE2A8), weit: 5);
    for (final x in const [140.0, 180.0, 220.0]) {
      _r(c, x, 168, 34, 60, const Color(0xFF6E3622), r: 3);
      _r(c, x + 4, 172, 26, 52, const Color(0xFF5A2A1A), r: 2);
    }
    // Lampen.
    for (final x in const [108.0, 292.0]) {
      _schein(c, x, 76, 34, const Color(0x88FFE9B0));
      _p(c, [x - 9, 66, x + 9, 66, x + 5, 86, x - 5, 86], const Color(0xFFFFEBC0));
      _r(c, x - 1.5, 86, 3, 14, const Color(0xFFC9923C));
    }
  }

  static void _saal(Canvas c) {
    _tapete(c, const Color(0xFF34120F), const Color(0x22F2B65A));
    // Vorhang, Leinwand, Bühnenrahmen.
    _schein(c, 200, 88, 180, const Color(0x44FFE9C0));
    _r(c, 92, 22, 216, 146, const Color(0xFFC9923C), r: 4, schatten: true);
    _r(c, 97, 27, 206, 136, const Color(0xFF1A0908));
    for (final (x, w) in const [(97.0, 26.0), (277.0, 26.0)]) {
      for (var i = 0; i < 4; i++) {
        _r(c, x + i * w / 4, 27, w / 4 + 0.5, 136, i.isEven ? const Color(0xFF9A2A24) : const Color(0xFF6E1A16));
      }
    }
    _r(c, 126, 36, 148, 112, const Color(0xFFEFE4CB));
    _schein(c, 200, 92, 80, const Color(0xAAFFFFFF));
    // Das Klavier davor.
    _r(c, 226, 132, 86, 60, const Color(0xFF1C0F0C), r: 3, schatten: true);
    _r(c, 218, 160, 100, 9, const Color(0xFF2E1A14));
    _r(c, 224, 156, 88, 5, const Color(0xFFF7EFDC));
    for (var i = 0; i < 14; i++) {
      if (i % 7 != 2 && i % 7 != 6) _r(c, 229 + i * 6.1, 156, 2.6, 3, const Color(0xFF120806));
    }
    _p(c, [246, 130, 292, 130, 288, 112, 250, 112], const Color(0xFFF1E5C8));
    _schein(c, 306, 118, 24, const Color(0xAAFFD88A));
    _p(c, [298, 108, 314, 108, 318, 118, 294, 118], const Color(0xFFD9A441));
    // Sesselreihen.
    for (final (y, d, f) in const [(196.0, 0.0, Color(0xFF7A1F1C)), (216.0, 14.0, Color(0xFF611614)), (238.0, 0.0, Color(0xFF460F0E))]) {
      for (var x = -20.0 + d; x < 410; x += 30) {
        _r(c, x, y, 26, 60, f, r: 9, schatten: true);
      }
    }
  }

  static void _kabine(Canvas c) {
    c.drawRect(Offset.zero & _g, Paint()..color = const Color(0xFF3E4A4A));
    for (var y = 0.0; y < 260; y += 22) {
      for (var x = (y ~/ 22).isEven ? 0.0 : -22.0; x < 400; x += 44) {
        _r(c, x, y, 42, 20, const Color(0xFF465453));
      }
    }
    _schein(c, 128, 90, 170, const Color(0x66FFD88A));
    // Das Fenster in den Saal, und der Strahl hindurch.
    _r(c, 20, 74, 34, 30, const Color(0xFF14100E), schatten: true);
    _p(c, [112, 92, 112, 100, 24, 104, 24, 76], const Color(0x99FFF3CC));
    // Regal mit Filmdosen.
    for (final y in const [58.0, 112.0]) {
      _r(c, 252, y, 140, 5, const Color(0xFF5A3420), schatten: true);
    }
    for (final (x, y, n) in const [(262.0, 58.0, 4), (300.0, 58.0, 6), (340.0, 58.0, 3), (262.0, 112.0, 5), (304.0, 112.0, 3), (344.0, 112.0, 5)]) {
      for (var i = 0; i < n; i++) {
        _r(c, x, y - 6.0 - i * 6, 32, 5, i.isEven ? const Color(0xFFB9AFA0) : const Color(0xFF9A8E7E), r: 1.5);
      }
    }
    // Der Projektor.
    const eisen = Color(0xFF221A18), hell = Color(0xFF4A3A34);
    _r(c, 128, 170, 14, 90, eisen);
    _p(c, [96, 260, 174, 260, 150, 236, 120, 236], eisen);
    _r(c, 104, 118, 66, 56, eisen, r: 4, schatten: true);
    _r(c, 168, 126, 46, 40, hell, r: 6, schatten: true);
    _r(c, 184, 112, 10, 16, hell);
    _r(c, 86, 92, 28, 13, const Color(0xFFC9923C), r: 2);
    _r(c, 104, 88, 34, 36, hell, r: 3, schatten: true);
    for (final (x, y) in const [(118.0, 58.0), (152.0, 196.0)]) {
      _k(c, x + 2, y + 3, 30, const Color(0x55100604));
      _k(c, x, y, 30, eisen);
      _k(c, x, y, 26, const Color(0xFF6A5A50));
      for (var i = 0; i < 5; i++) {
        final a = i * 2 * math.pi / 5 - 0.4;
        _k(c, x + math.cos(a) * 15, y + math.sin(a) * 15, 6.4, eisen);
      }
      _k(c, x, y, 4, const Color(0xFFC9923C));
    }
    // Die Kurbel.
    c.drawLine(
        const Offset(148, 148),
        const Offset(166, 134),
        Paint()
          ..color = const Color(0xFFC9923C)
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round);
    _k(c, 166, 134, 4.6, const Color(0xFFA8281F));
    _k(c, 148, 148, 5, const Color(0xFFC9923C));
    _r(c, 176, 136, 8, 18, const Color(0xFFFFE9B0), r: 2);
    // Tisch mit der Keksdose.
    _r(c, 246, 186, 160, 8, const Color(0xFF6E4426), schatten: true);
    _r(c, 256, 194, 8, 66, const Color(0xFF4A2C18));
    _r(c, 296, 160, 42, 26, const Color(0xFFA8281F), r: 4, schatten: true);
    _r(c, 294, 156, 46, 8, const Color(0xFFD9A441), r: 3);
    _schrift(c, 'KEKS', 317, 175, 9, const Color(0xFFF7E9CF));
  }

  static void _dahinter(Canvas c) {
    c.drawRect(Offset.zero & _g, Paint()..color = const Color(0xFF1E1420));
    // Die Leinwand von hinten: Das Licht kommt durch.
    _schein(c, 200, 84, 220, const Color(0x66FFE2B0));
    _r(c, 70, 14, 260, 150, const Color(0xFFCDBB98));
    _schein(c, 200, 84, 130, const Color(0xBBFFF6DE));
    for (final x in const [66.0, 326.0]) {
      _r(c, x, 0, 8, 190, const Color(0xFF4A2C18), schatten: true);
    }
    _r(c, 0, 8, 400, 7, const Color(0xFF4A2C18), schatten: true);
    final seil = Paint()
      ..color = const Color(0xFF8A6A40)
      ..strokeWidth = 2;
    for (var i = 0; i < 9; i++) {
      c.drawLine(Offset(74 + i * 31.5, 15), Offset(80 + i * 31.5, 24), seil);
    }
    // Das Schattenbild eines Vogels, spiegelverkehrt.
    c.drawPath(
        Path()
          ..moveTo(150, 60)
          ..quadraticBezierTo(172, 40, 200, 66)
          ..quadraticBezierTo(228, 40, 250, 60)
          ..quadraticBezierTo(224, 60, 204, 88)
          ..lineTo(196, 88)
          ..quadraticBezierTo(176, 60, 150, 60)
          ..close(),
        Paint()..color = const Color(0x44301810));
    // Poldis Tisch: Donnerblech, Schuhe, Kokosnuss, Hupe, Regenrohr.
    _p(c, [22, 62, 58, 54, 62, 170, 26, 176], const Color(0xFF8E9AA0), schatten: true);
    _p(c, [30, 64, 38, 62, 42, 172, 34, 174], const Color(0xFFB9C4C8));
    _r(c, 60, 182, 290, 10, const Color(0xFF6E4426), r: 2, schatten: true);
    _r(c, 74, 192, 9, 70, const Color(0xFF4A2C18));
    _r(c, 326, 192, 9, 70, const Color(0xFF4A2C18));
    c.drawArc(const Rect.fromLTWH(92, 162, 30, 38), math.pi, math.pi, true, Paint()..color = const Color(0xFF7A4A28));
    c.drawArc(const Rect.fromLTWH(118, 164, 28, 34), math.pi, math.pi, true, Paint()..color = const Color(0xFF8E5A34));
    _p(c, [164, 182, 164, 160, 172, 160, 178, 172, 192, 175, 193, 182], const Color(0xFF1C0F0C));
    _p(c, [214, 182, 214, 166, 236, 172, 236, 178], const Color(0xFFD9A441));
    _k(c, 240, 175, 8, const Color(0xFF3A1612));
    _r(c, 258, 150, 34, 32, const Color(0xFF5A6A60), r: 3);
    _r(c, 256, 148, 38, 5, const Color(0xFF7E9086), r: 2);
    c.save();
    c.translate(316, 160);
    c.rotate(0.3);
    _r(c, -5, -26, 10, 52, const Color(0xFFB98A4A), r: 5);
    c.restore();
  }

  static void _leuchttisch(Canvas c) {
    c.drawRect(Offset.zero & _g, Paint()..color = const Color(0xFF241A1C));
    _schein(c, 200, 170, 220, const Color(0x88FFE9B8));
    _schein(c, 330, 40, 60, const Color(0x55FFD88A));
    // Streifen hängen zum Trocknen an der Leine.
    c.drawLine(
        const Offset(0, 26),
        const Offset(400, 34),
        Paint()
          ..color = const Color(0xFF8A6A40)
          ..strokeWidth = 1.6);
    for (var i = 0; i < 9; i++) {
      final x = 22.0 + i * 44, y = 27.0 + i * 0.9, h = 60.0 + (i * 37) % 46;
      _r(c, x, y, 16, h, const Color(0xFF120A0A), schatten: true);
      for (var k = 0.0; k < h - 10; k += 12) {
        _r(c, x + 3.5, y + 4 + k, 9, 9, const [Color(0xFF7E5A2A), Color(0xFF3E5A72), Color(0xFF7A3430)][i % 3]);
      }
      _r(c, x + 5, y - 5, 6, 9, const Color(0xFFC9A36A), r: 1.5);
    }
    // Der Tisch mit der Milchglasscheibe.
    _p(c, [30, 168, 370, 168, 400, 260, 0, 260], const Color(0xFF6E4426), schatten: true);
    _p(c, [96, 176, 304, 176, 326, 236, 74, 236], const Color(0xFFFFF6DC));
    _p(c, [60, 194, 340, 194, 344, 216, 56, 216], const Color(0xFF120A0A));
    for (var i = 0; i < 9; i++) {
      _p(c, [70 + i * 30.0, 198, 92 + i * 30.0, 198, 92 + i * 30.2, 212, 68 + i * 30.2, 212], i == 5 ? const Color(0xFFFFF6DC) : const Color(0xFFB98A4A));
    }
    _p(c, [352, 180, 362, 176, 366, 190, 356, 194], const Color(0xFFB9AFA0));
  }

  @override
  bool shouldRepaint(Ortsbild alt) => alt.ort != ort;
}
