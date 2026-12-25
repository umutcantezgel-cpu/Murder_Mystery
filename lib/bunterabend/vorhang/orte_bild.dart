import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../ui/als_bild.dart';
import '../buehne.dart' show maleSamt;
import 'staffel.dart';

const _holz = Color(0xFF7A4E2C), _holzTief = Color(0xFF3B2213), _messing = Color(0xFFE3B346), _papier = Color(0xFFF3E6C8), _tinte = Color(0xFF241510);

/// Ein Ort im Theater, wie man ihn hinter der vierten Wand sieht.
class Ortbild extends StatelessWidget {
  const Ortbild(this.ort, {super.key});
  final Theaterort ort;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(child: AlsBild(child: CustomPaint(painter: _Ortmaler(ort), child: const SizedBox.expand())));
}

class _Ortmaler extends CustomPainter {
  const _Ortmaler(this.ort);
  final Theaterort ort;

  @override
  void paint(Canvas c, Size s) => maleOrt(c, Offset.zero & s, ort);

  @override
  bool shouldRepaint(_Ortmaler alt) => alt.ort != ort;
}

/// Zeichnet [ort] in [r]. Gezeichnet wird in Einheiten der Höhe, damit ein breites Bild mehr Wand zeigt und nichts verzerrt.
/// Ohne [licht] ist dort alles dunkel.
void maleOrt(Canvas c, Rect r, Theaterort ort, {bool licht = true}) {
  c
    ..save()
    ..clipRect(r)
    ..translate(r.center.dx, r.top)
    ..scale(r.height);
  final b = r.width / r.height / 2, raum = _Raum(c, b);
  raum.wand(switch (ort) {
    Theaterort.schnuerboden => const Color(0xFF4A3A34),
    Theaterort.licht => const Color(0xFF38465A),
    Theaterort.loge => const Color(0xFF7A2859),
    Theaterort.garderobe => const Color(0xFF4F6B4A),
    Theaterort.maske => const Color(0xFF9A5B6A),
    Theaterort.souffleur => const Color(0xFF5A4630),
    Theaterort.graben => const Color(0xFF3B3450),
    Theaterort.requisite => const Color(0xFF6A5236),
    Theaterort.unterbuehne => const Color(0xFF3E3B3A),
    Theaterort.kasse => const Color(0xFF2F5F66),
  });
  switch (ort) {
    case Theaterort.schnuerboden:
      raum.schnuerboden();
    case Theaterort.licht:
      raum.licht();
    case Theaterort.loge:
      raum.loge();
    case Theaterort.garderobe:
      raum.garderobe();
    case Theaterort.maske:
      raum.maske();
    case Theaterort.souffleur:
      raum.souffleur();
    case Theaterort.graben:
      raum.graben();
    case Theaterort.requisite:
      raum.requisite();
    case Theaterort.unterbuehne:
      raum.unterbuehne();
    case Theaterort.kasse:
      raum.kasse();
  }
  c.restore();
  if (!licht) c.drawRect(r, Paint()..color = const Color(0xC40A0508));
}

/// Von -[b] bis [b] breit, von 0 bis 1 hoch, der Boden liegt bei [boden].
class _Raum {
  _Raum(this.c, this.b);
  final Canvas c;
  final double b;
  static const boden = 0.86;

  Paint _f(Color f) => Paint()..color = f;
  Paint _s(Color f, double w) => Paint()
    ..color = f
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = w;
  Paint _v(Rect r, Color f, [double um = 0.32]) => Paint()..shader = ui.Gradient.linear(r.topLeft, r.bottomRight, [Color.lerp(f, Colors.white, um)!, f, Color.lerp(f, Colors.black, um + 0.08)!], const [0, 0.45, 1]);

  void _kasten(Rect r, Color f, {double rund = 0.01}) {
    final rr = RRect.fromRectAndRadius(r, Radius.circular(rund));
    c
      ..drawRRect(rr.shift(const Offset(0.012, 0.014)), _f(const Color(0x55000000)))
      ..drawRRect(rr, _v(r, f))
      ..drawRRect(rr, _s(const Color(0x99190D07), 0.008));
  }

  void _oval(Rect r, Color f) => c
    ..drawOval(r, _v(r, f))
    ..drawOval(r, _s(const Color(0x99190D07), 0.008));

  void _form(Path p, Color f) => c
    ..drawPath(p.shift(const Offset(0.01, 0.012)), _f(const Color(0x44000000)))
    ..drawPath(p, _v(p.getBounds(), f))
    ..drawPath(p, _s(const Color(0x99190D07), 0.008));

  void _strich(double x1, double y1, double x2, double y2, Color f, double w) => c.drawLine(Offset(x1, y1), Offset(x2, y2), _s(f, w));

  void wand(Color f) {
    final r = Rect.fromLTRB(-b, 0, b, 1);
    c
      ..drawRect(r, Paint()..shader = ui.Gradient.linear(Offset.zero, const Offset(0, 1), [Color.lerp(f, Colors.black, 0.35)!, f, Color.lerp(f, Colors.black, 0.2)!], const [0, 0.5, 1]))
      ..drawRect(r, Paint()..shader = ui.Gradient.radial(const Offset(0, 0.32), 0.75, const [Color(0x66FFE3A6), Color(0x00FFE3A6)]))
      ..drawRect(Rect.fromLTRB(-b, boden, b, 1), Paint()..shader = ui.Gradient.linear(const Offset(0, boden), const Offset(0, 1), const [_holz, _holzTief]))
      ..drawRect(Rect.fromLTRB(-b, boden - 0.022, b, boden), _f(const Color(0xAA2A170B)));
    for (var x = -b + 0.11; x < b; x += 0.21) {
      _strich(x, boden + 0.01, x + 0.04, 1, const Color(0x55190D07), 0.007);
    }
  }

  void schnuerboden() {
    // Balken, Rollen und Seile.
    for (final y in const [0.1, 0.2]) {
      _kasten(Rect.fromLTRB(-b - 0.02, y, b + 0.02, y + 0.045), _holz, rund: 0);
    }
    for (var x = -b + 0.13; x < b; x += 0.24) {
      _strich(x, 0.14, x, 0.78, const Color(0xFFC9A66B), 0.014);
      _oval(Rect.fromCircle(center: Offset(x, 0.17), radius: 0.035), _messing);
    }
    // Der Mond, etwas schief, und eine Wolke aus Pappe.
    _strich(-0.22, 0.16, -0.22, 0.32, const Color(0xFFC9A66B), 0.012);
    final mond = Path.from(Path()..addOval(Rect.fromCircle(center: const Offset(-0.22, 0.47), radius: 0.17)));
    _form(mond, const Color(0xFFF5D779));
    c
      ..drawCircle(const Offset(-0.29, 0.44), 0.018, _f(_tinte))
      ..drawCircle(const Offset(-0.17, 0.43), 0.018, _f(_tinte))
      ..drawArc(Rect.fromCircle(center: const Offset(-0.23, 0.5), radius: 0.07), 0.3, 2.3, false, _s(_tinte, 0.013))
      ..drawCircle(const Offset(-0.33, 0.52), 0.022, _f(const Color(0x66E07A4A)));
    final wolke = Path()
      ..addOval(const Rect.fromLTRB(0.06, 0.4, 0.24, 0.56))
      ..addOval(const Rect.fromLTRB(0.17, 0.34, 0.37, 0.55))
      ..addOval(const Rect.fromLTRB(0.3, 0.41, 0.46, 0.56));
    c
      ..drawPath(wolke.shift(const Offset(0.012, 0.014)), _f(const Color(0x55000000)))
      ..drawPath(wolke, _f(const Color(0xFFDDE6EC)));
    // Sandsäcke an der Wand und der Steg.
    for (final (x, h) in const [(0.12, 0.13), (0.24, 0.16), (0.36, 0.12)]) {
      _form(Path()..addRRect(RRect.fromRectAndCorners(Rect.fromLTRB(x - 0.05, boden - h, x + 0.05, boden), topLeft: const Radius.circular(0.03), topRight: const Radius.circular(0.03), bottomLeft: const Radius.circular(0.05), bottomRight: const Radius.circular(0.05))), const Color(0xFFB79A6A));
      _strich(x - 0.03, boden - h + 0.025, x + 0.03, boden - h + 0.025, _holzTief, 0.012);
    }
  }

  void licht() {
    // Der Kegel, dann der Scheinwerfer auf dem Stativ.
    c.drawPath(
      Path()
        ..moveTo(0.02, 0.36)
        ..lineTo(b + 0.1, 0.42)
        ..lineTo(b + 0.1, 0.98)
        ..lineTo(0, 0.5)
        ..close(),
      Paint()..shader = ui.Gradient.linear(const Offset(0, 0.42), Offset(b, 0.62), const [Color(0xCCFFF1BE), Color(0x11FFF1BE)]),
    );
    for (final x in const [-0.36, -0.2, -0.04]) {
      _strich(-0.19, 0.5, x, boden, const Color(0xFF1D222B), 0.024);
    }
    c
      ..save()
      ..translate(-0.17, 0.42)
      ..rotate(0.16);
    _kasten(const Rect.fromLTRB(-0.17, -0.12, 0.12, 0.12), const Color(0xFF3B4252), rund: 0.04);
    _oval(const Rect.fromLTRB(0.06, -0.14, 0.2, 0.14), const Color(0xFFFFEFB4));
    for (final x in const [-0.12, -0.07, -0.02]) {
      _strich(x, -0.07, x, 0.07, const Color(0xFF1B1F28), 0.014);
    }
    c.restore();
    // Leiter und bunte Folien.
    final lx = math.min(b - 0.12, 0.38);
    for (final x in [lx - 0.07, lx + 0.07]) {
      _strich(x, 0.12, x, boden, const Color(0xFFB68A52), 0.02);
    }
    for (var y = 0.2; y < boden - 0.03; y += 0.11) {
      _strich(lx - 0.07, y, lx + 0.07, y, const Color(0xFFD0A567), 0.016);
    }
    for (final (i, f) in const [Color(0xFFD2453A), Color(0xFFE9B93B), Color(0xFF3E8FC2)].indexed) {
      _kasten(Rect.fromLTWH(-0.44 + i * 0.05, 0.12 + i * 0.035, 0.11, 0.11), f);
    }
  }

  void loge() {
    // Hinten zwei Stühle und das Glas voller Knöpfe auf der Brüstung, davor der Samt.
    for (final x in const [-0.2, 0.13]) {
      _form(Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTRB(x - 0.1, 0.26, x + 0.1, 0.66), const Radius.circular(0.09))), const Color(0xFFA32A3A));
      _strich(x - 0.1, 0.36, x - 0.1, 0.66, _messing, 0.014);
      _strich(x + 0.1, 0.36, x + 0.1, 0.66, _messing, 0.014);
    }
    c
      ..save()
      ..clipRect(Rect.fromLTRB(-b, 0.6, b, 0.97));
    maleSamt(c, Rect.fromLTRB(-b, 0.6, b, 0.95), falte: 0.13);
    c.restore();
    _kasten(Rect.fromLTRB(-b - 0.02, 0.555, b + 0.02, 0.62), _messing, rund: 0.02);
    const glas = Rect.fromLTRB(0.17, 0.33, 0.37, 0.56);
    c.drawRRect(RRect.fromRectAndRadius(glas, const Radius.circular(0.035)), _f(const Color(0x66DDF0F2)));
    final w = math.Random(4);
    for (var i = 0; i < 34; i++) {
      final p = Offset(0.195 + w.nextDouble() * 0.15, 0.41 + w.nextDouble() * 0.13);
      c.drawCircle(p, 0.017, _f(const [Color(0xFFD2453A), Color(0xFFE9B93B), Color(0xFF3E8FC2), Color(0xFFEDE3D0), Color(0xFF5A8A4C)][i % 5]));
    }
    c
      ..drawRRect(RRect.fromRectAndRadius(glas, const Radius.circular(0.035)), _s(const Color(0xCCEFFBFC), 0.012))
      ..drawLine(const Offset(0.2, 0.38), const Offset(0.2, 0.5), _s(const Color(0x99FFFFFF), 0.012));
    _kasten(const Rect.fromLTRB(0.18, 0.3, 0.36, 0.345), _messing);
    // Ein Opernglas liegt bereit.
    for (final x in const [-0.31, -0.22]) {
      _oval(Rect.fromCircle(center: Offset(x, 0.52), radius: 0.043), const Color(0xFF3B2A4A));
      c.drawCircle(Offset(x, 0.52), 0.024, _f(const Color(0xFF9EC4D6)));
    }
    _strich(-0.27, 0.51, -0.26, 0.51, _messing, 0.02);
  }

  void garderobe() {
    _kasten(const Rect.fromLTRB(-0.44, 0.17, 0.44, 0.2), _holz);
    const maentel = [(Color(0xFF8E2F3C), -0.35, 0.44), (Color(0xFF2F5C78), -0.2, 0.5), (Color(0xFFC98B32), -0.06, 0.4), (Color(0xFF4E3B68), 0.09, 0.47)];
    for (final (f, x, l) in maentel) {
      _strich(x, 0.19, x, 0.25, _messing, 0.012);
      _form(
        Path()
          ..moveTo(x - 0.02, 0.25)
          ..lineTo(x + 0.02, 0.25)
          ..lineTo(x + 0.075, 0.31)
          ..lineTo(x + 0.085, 0.25 + l)
          ..lineTo(x - 0.085, 0.25 + l)
          ..lineTo(x - 0.075, 0.31)
          ..close(),
        f,
      );
      _strich(x, 0.3, x, 0.23 + l, const Color(0x66000000), 0.008);
    }
    // Der Hutständer mit einem leeren Haken.
    _strich(0.32, 0.3, 0.32, boden, _holzTief, 0.03);
    _strich(0.2, boden - 0.01, 0.44, boden - 0.01, _holzTief, 0.03);
    for (final x in const [0.23, 0.41]) {
      _strich(0.32, 0.37, x, 0.31, _holz, 0.022);
    }
    _oval(const Rect.fromLTRB(0.14, 0.265, 0.32, 0.31), const Color(0xFF2A2230));
    _kasten(const Rect.fromLTRB(0.175, 0.17, 0.285, 0.285), const Color(0xFF2A2230), rund: 0.02);
    c.drawRect(const Rect.fromLTRB(0.177, 0.25, 0.283, 0.275), _f(const Color(0xFF3E8FC2)));
  }

  void maske() {
    // Der Spiegel mit den Lampen, davor der Tisch.
    const spiegel = Rect.fromLTRB(-0.24, 0.1, 0.24, 0.56);
    _kasten(spiegel.inflate(0.045), _messing, rund: 0.05);
    c
      ..drawRRect(RRect.fromRectAndRadius(spiegel, const Radius.circular(0.02)), Paint()..shader = ui.Gradient.linear(spiegel.topLeft, spiegel.bottomRight, const [Color(0xFFE8F4F2), Color(0xFF9DB9BE), Color(0xFF6E8C96)], const [0, 0.5, 1]))
      ..drawLine(const Offset(-0.18, 0.34), const Offset(0.02, 0.14), _s(const Color(0x88FFFFFF), 0.03))
      ..drawLine(const Offset(-0.1, 0.4), const Offset(0.09, 0.2), _s(const Color(0x66FFFFFF), 0.014));
    for (var i = 0; i < 5; i++) {
      for (final o in [Offset(-0.264, 0.12 + i * 0.105), Offset(0.264, 0.12 + i * 0.105), Offset(-0.2 + i * 0.1, 0.077)]) {
        c
          ..drawCircle(o, 0.04, _f(const Color(0x40FFF0B0)))
          ..drawCircle(o, 0.02, _f(const Color(0xFFFFF6D0)));
      }
    }
    _kasten(Rect.fromLTRB(-math.min(b, 0.46), 0.66, math.min(b, 0.46), 0.72), _holz);
    for (final x in const [-0.36, 0.36]) {
      _strich(x, 0.72, x, boden, _holzTief, 0.03);
    }
    // Pinsel im Becher, Puderdose, ein Bart auf der Leine.
    for (final (x, w) in const [(-0.3, -0.05), (-0.27, 0.0), (-0.24, 0.05)]) {
      _strich(x, 0.6, x + w, 0.45, _holzTief, 0.014);
      _strich(x + w, 0.45, x + w * 1.4, 0.41, const Color(0xFFEBC9A6), 0.028);
    }
    _kasten(const Rect.fromLTRB(-0.33, 0.56, -0.21, 0.665), const Color(0xFF3E7F86));
    _oval(const Rect.fromLTRB(0.05, 0.61, 0.23, 0.67), const Color(0xFFF0B7C0));
    _oval(const Rect.fromLTRB(0.09, 0.575, 0.2, 0.645), const Color(0xFFFFF1EA));
    if (b > 0.4) {
      _strich(0.29, 0.17, b, 0.13, const Color(0xFFE8DCC0), 0.008);
      _form(
        Path()
          ..moveTo(b - 0.15, 0.15)
          ..lineTo(b - 0.02, 0.145)
          ..quadraticBezierTo(b - 0.03, 0.31, b - 0.09, 0.34)
          ..quadraticBezierTo(b - 0.14, 0.29, b - 0.15, 0.15)
          ..close(),
        const Color(0xFF8A5A34),
      );
    }
  }

  void souffleur() {
    // Der Kasten von innen: Muschel, Lampe, Buch und Strickzeug.
    final muschel = Path()
      ..moveTo(-0.4, 0.62)
      ..quadraticBezierTo(-0.4, 0.08, 0, 0.08)
      ..quadraticBezierTo(0.4, 0.08, 0.4, 0.62)
      ..close();
    _form(muschel, const Color(0xFF2B1A12));
    c.drawPath(muschel, Paint()..shader = ui.Gradient.radial(const Offset(0.12, 0.34), 0.4, const [Color(0xB3FFE39A), Color(0x00FFE39A)]));
    for (var i = -3; i <= 3; i++) {
      _strich(i * 0.03, 0.6, i * 0.115, 0.36 - (3 - i.abs()) * 0.075, const Color(0x55E3B346), 0.01);
    }
    _kasten(Rect.fromLTRB(-math.min(b, 0.45), 0.6, math.min(b, 0.45), 0.67), _holz);
    _strich(0.22, 0.6, 0.22, 0.42, _messing, 0.018);
    _form(
      Path()
        ..moveTo(0.13, 0.42)
        ..lineTo(0.31, 0.42)
        ..lineTo(0.27, 0.32)
        ..lineTo(0.17, 0.32)
        ..close(),
      const Color(0xFF3F8A5E),
    );
    // Das Buch liegt aufgeschlagen.
    for (final s in const [-1.0, 1.0]) {
      c.drawPath(
        Path()
          ..moveTo(-0.1, 0.585)
          ..quadraticBezierTo(-0.1 + s * 0.08, 0.53, -0.1 + s * 0.17, 0.56)
          ..lineTo(-0.1 + s * 0.15, 0.45)
          ..quadraticBezierTo(-0.1 + s * 0.07, 0.42, -0.1, 0.475)
          ..close(),
        _f(s < 0 ? _papier : const Color(0xFFE6D5B0)),
      );
      for (final y in const [0.485, 0.51, 0.535]) {
        _strich(-0.1 + s * 0.035, y, -0.1 + s * 0.12, y - 0.012, const Color(0x88241510), 0.006);
      }
    }
    // Das Strickzeug unten.
    _oval(const Rect.fromLTRB(-0.16, 0.72, 0.02, 0.88), const Color(0xFFD27A45));
    for (final a in const [0.3, 1.1, 1.9]) {
      c.drawArc(const Rect.fromLTRB(-0.14, 0.73, 0, 0.87), a, 1.8, false, _s(const Color(0x88743A18), 0.008));
    }
    _strich(-0.15, 0.68, 0.08, 0.86, const Color(0xFFE4DDCF), 0.013);
    _strich(0.04, 0.68, -0.13, 0.88, const Color(0xFFE4DDCF), 0.013);
  }

  void graben() {
    // Ein Notenpult, eine Tuba, eine Pauke.
    _strich(-0.27, 0.42, -0.27, boden, const Color(0xFF1B1720), 0.02);
    _strich(-0.37, boden - 0.01, -0.17, boden - 0.01, const Color(0xFF1B1720), 0.022);
    c
      ..save()
      ..translate(-0.27, 0.33)
      ..rotate(-0.08);
    _kasten(const Rect.fromLTRB(-0.15, -0.12, 0.15, 0.11), const Color(0xFF2A2230));
    c.drawRect(const Rect.fromLTRB(-0.125, -0.1, 0.125, 0.09), _f(_papier));
    for (var z = 0; z < 3; z++) {
      for (var i = 0; i < 4; i++) {
        _strich(-0.11, -0.082 + z * 0.06 + i * 0.011, 0.11, -0.082 + z * 0.06 + i * 0.011, const Color(0x77241510), 0.003);
      }
      for (var i = 0; i < 5; i++) {
        final n = Offset(-0.09 + i * 0.045, -0.07 + z * 0.06 + (i * 7 % 4 - 1.5) * 0.008);
        c
          ..drawCircle(n, 0.009, _f(_tinte))
          ..drawLine(n + const Offset(0.008, 0), n + const Offset(0.008, -0.028), _s(_tinte, 0.004));
      }
    }
    c.restore();
    // Die Tuba.
    const blech = Color(0xFFE0A93A);
    _form(
      Path()
        ..moveTo(0.02, 0.14)
        ..quadraticBezierTo(0.13, 0.2, 0.25, 0.13)
        ..quadraticBezierTo(0.2, 0.3, 0.2, 0.44)
        ..lineTo(0.1, 0.44)
        ..quadraticBezierTo(0.1, 0.28, 0.02, 0.14)
        ..close(),
      blech,
    );
    c
      ..drawOval(const Rect.fromLTRB(0.02, 0.1, 0.25, 0.18), _f(const Color(0xFF6B4312)))
      ..drawOval(const Rect.fromLTRB(0.02, 0.1, 0.25, 0.18), _s(const Color(0xFFFFDF8A), 0.012))
      ..drawOval(const Rect.fromLTRB(0.08, 0.42, 0.34, 0.76), _s(_holzTief, 0.075))
      ..drawOval(const Rect.fromLTRB(0.08, 0.42, 0.34, 0.76), _s(blech, 0.058))
      ..drawArc(const Rect.fromLTRB(0.09, 0.43, 0.33, 0.75), 3.4, 1.8, false, _s(const Color(0xFFFFE7A8), 0.012));
    for (final x in const [0.17, 0.21, 0.25]) {
      _strich(x, 0.5, x, 0.66, const Color(0xFFFFE7A8), 0.02);
    }
    _strich(0.3, 0.46, 0.37, 0.36, blech, 0.024);
    // Die Pauke vorn.
    _form(
      Path()
        ..moveTo(-0.16, 0.7)
        ..quadraticBezierTo(-0.15, 0.92, 0, 0.93)
        ..quadraticBezierTo(0.13, 0.92, 0.14, 0.7)
        ..close(),
      const Color(0xFFB0532E),
    );
    _oval(const Rect.fromLTRB(-0.17, 0.655, 0.15, 0.745), _papier);
  }

  void requisite() {
    // Ein Regal bis unter die Decke und davor ein Baum aus Pappe.
    _kasten(const Rect.fromLTRB(-0.45, 0.1, 0.16, boden), const Color(0xFF3E2716));
    for (final y in const [0.32, 0.56, 0.8]) {
      _kasten(Rect.fromLTRB(-0.45, y, 0.16, y + 0.028), _holz, rund: 0);
    }
    // Oben: Krone, Kugel, Vase.
    _form(
      Path()
        ..moveTo(-0.41, 0.32)
        ..lineTo(-0.42, 0.2)
        ..lineTo(-0.375, 0.255)
        ..lineTo(-0.34, 0.17)
        ..lineTo(-0.305, 0.255)
        ..lineTo(-0.26, 0.2)
        ..lineTo(-0.27, 0.32)
        ..close(),
      _messing,
    );
    _oval(Rect.fromCircle(center: const Offset(-0.15, 0.25), radius: 0.068), const Color(0xFF5BA0B8));
    _form(
      Path()
        ..moveTo(-0.01, 0.18)
        ..lineTo(0.07, 0.18)
        ..quadraticBezierTo(0.05, 0.22, 0.09, 0.26)
        ..quadraticBezierTo(0.09, 0.32, 0.03, 0.32)
        ..quadraticBezierTo(-0.03, 0.32, -0.03, 0.26)
        ..quadraticBezierTo(0.01, 0.22, -0.01, 0.18)
        ..close(),
      const Color(0xFFD0674A),
    );
    // Mitte: Bücher, Wecker, Schere.
    for (final (i, f) in const [Color(0xFF8E2F3C), Color(0xFF2F5C78), Color(0xFFC98B32), Color(0xFF4E7434)].indexed) {
      _kasten(Rect.fromLTRB(-0.42 + i * 0.042, 0.4 + (i % 2) * 0.02, -0.382 + i * 0.042, 0.56), f);
    }
    _oval(Rect.fromCircle(center: const Offset(-0.14, 0.49), radius: 0.065), const Color(0xFFD9C9A5));
    _strich(-0.14, 0.49, -0.14, 0.45, _tinte, 0.01);
    _strich(-0.14, 0.49, -0.11, 0.5, _tinte, 0.01);
    for (final x in const [-0.18, -0.1]) {
      c.drawCircle(Offset(x, 0.425), 0.022, _f(_messing));
    }
    _strich(-0.02, 0.55, 0.08, 0.42, const Color(0xFFC9D2D6), 0.016);
    _strich(0.08, 0.55, 0, 0.42, const Color(0xFFC9D2D6), 0.016);
    c
      ..drawCircle(const Offset(-0.03, 0.55), 0.02, _s(const Color(0xFFC8382E), 0.014))
      ..drawCircle(const Offset(0.09, 0.55), 0.02, _s(const Color(0xFFC8382E), 0.014));
    // Unten: ein Schraubstock und Kisten.
    _kasten(const Rect.fromLTRB(-0.4, 0.66, -0.2, 0.8), const Color(0xFF9A7A48));
    _kasten(const Rect.fromLTRB(-0.12, 0.7, 0.06, 0.8), const Color(0xFF5E6E78));
    _strich(-0.03, 0.66, -0.03, 0.72, const Color(0xFFB9C4CA), 0.03);
    // Der Pappbaum.
    _strich(0.31, 0.6, 0.31, boden, const Color(0xFF6A4526), 0.05);
    for (final (y, w) in const [(0.68, 0.17), (0.52, 0.14), (0.37, 0.1)]) {
      _form(
        Path()
          ..moveTo(0.31, y - 0.24)
          ..lineTo(0.31 + w, y)
          ..lineTo(0.31 - w, y)
          ..close(),
        const Color(0xFF4C8A4A),
      );
    }
  }

  void unterbuehne() {
    // Balken, die Treppe, Zinnobers Kiste und der Sack Konfetti.
    for (var x = -b + 0.1; x < b; x += 0.34) {
      _kasten(Rect.fromLTRB(x, 0, x + 0.05, boden), const Color(0xFF5A3A22), rund: 0);
    }
    _kasten(Rect.fromLTRB(-b, 0.06, b, 0.12), _holz, rund: 0);
    // Durch die Klappe fällt Licht.
    c.drawPath(
      Path()
        ..moveTo(-0.08, 0.12)
        ..lineTo(0.12, 0.12)
        ..lineTo(0.24, boden)
        ..lineTo(-0.2, boden)
        ..close(),
      Paint()..shader = ui.Gradient.linear(const Offset(0, 0.12), const Offset(0, boden), const [Color(0xAAFFE9A8), Color(0x22FFE9A8)]),
    );
    for (var i = 0; i < 6; i++) {
      final x = -b + 0.06 + i * 0.065, y = boden - 0.1 * (6 - i);
      _kasten(Rect.fromLTRB(-b, y + 0.06, x + 0.05, y + 0.095), _holz, rund: 0);
    }
    const kiste = Rect.fromLTRB(0.02, 0.58, 0.32, boden);
    _kasten(kiste, const Color(0xFF7A2432), rund: 0.02);
    for (final x in const [0.06, 0.28]) {
      _strich(x, 0.59, x, boden - 0.01, _messing, 0.016);
    }
    c.drawPath(_stern(const Offset(0.17, 0.72), 0.075), _f(const Color(0xFFF5D779)));
    final sack = Path()
      ..moveTo(-0.17, 0.62)
      ..quadraticBezierTo(-0.3, 0.72, -0.27, boden)
      ..lineTo(-0.02, boden)
      ..quadraticBezierTo(0, 0.72, -0.11, 0.62)
      ..close();
    _form(sack, const Color(0xFFC9AE7C));
    _strich(-0.18, 0.635, -0.1, 0.635, _holzTief, 0.014);
    final w = math.Random(9);
    for (var i = 0; i < 40; i++) {
      final o = Offset(-0.34 + w.nextDouble() * 0.42, 0.5 + w.nextDouble() * 0.44);
      c.drawCircle(o, 0.009, _f(const [Color(0xFFD2453A), Color(0xFFF5D779), Color(0xFF6CB3D9), Color(0xFFE88FB2), Color(0xFF8CC06A)][i % 5]));
    }
  }

  static Path _stern(Offset m, double r) {
    final p = Path();
    for (var i = 0; i < 10; i++) {
      final o = m + Offset.fromDirection(-math.pi / 2 + i * math.pi / 5, i.isEven ? r : r * 0.45);
      i == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
    }
    return p..close();
  }

  void kasse() {
    // Das Fenster mit dem Gitter, davor Kleingeld und eine Rolle Karten.
    const fenster = Rect.fromLTRB(-0.27, 0.2, 0.27, 0.62);
    _kasten(fenster.inflate(0.05), _holz, rund: 0.02);
    c.drawRect(fenster, Paint()..shader = ui.Gradient.radial(const Offset(0, 0.36), 0.36, const [Color(0xFFFFE7AE), Color(0xFFB9772E)]));
    for (var i = 0; i <= 6; i++) {
      final x = -0.27 + i * 0.09;
      _strich(x, 0.2, x, 0.5, _messing, 0.013);
    }
    c.drawArc(const Rect.fromLTRB(-0.14, 0.42, 0.14, 0.7), math.pi, math.pi, false, _s(_messing, 0.018));
    _kasten(const Rect.fromLTRB(-0.24, 0.06, 0.24, 0.155), const Color(0xFF7A2859), rund: 0.02);
    for (var i = 0; i < 9; i++) {
      c.drawCircle(Offset(-0.2 + i * 0.05, 0.107), 0.013, _f(const Color(0xFFFFF1BE)));
    }
    _kasten(Rect.fromLTRB(-math.min(b, 0.44), 0.64, math.min(b, 0.44), 0.71), const Color(0xFF8A5A34));
    c.drawRect(Rect.fromLTRB(-math.min(b, 0.4), 0.71, math.min(b, 0.4), boden), _v(const Rect.fromLTRB(-0.4, 0.71, 0.4, boden), const Color(0xFF214A50)));
    for (final (x, n) in const [(-0.33, 7), (-0.27, 4), (-0.21, 2)]) {
      for (var i = 0; i < n; i++) {
        _oval(Rect.fromCenter(center: Offset(x, 0.632 - i * 0.022), width: 0.062, height: 0.026), i.isEven ? _messing : const Color(0xFFCDD3D6));
      }
    }
    _oval(const Rect.fromLTRB(0.16, 0.5, 0.31, 0.65), const Color(0xFFD9738A));
    c.drawCircle(const Offset(0.235, 0.575), 0.025, _f(const Color(0xFF5A1D2C)));
    c.drawPath(
      Path()
        ..moveTo(0.17, 0.62)
        ..quadraticBezierTo(0.08, 0.66, 0.1, 0.8)
        ..lineTo(0.17, 0.79)
        ..quadraticBezierTo(0.16, 0.69, 0.23, 0.65)
        ..close(),
      _f(const Color(0xFFE99BAE)),
    );
  }
}
