import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../ui/als_bild.dart';
import '../ui/pfade.dart';

/// Was für ein Haus es ist (`tool/maulwurf/orte.txt`).
enum Hausart { saeulen, bahnhof, hafen, villa, turm, kirmes, fabrik, glashaus, uhr, kuppel }

/// Die Zeichen der Orte, sie hängen als Schild an der Laterne vor dem Haus.
const einsatzzeichen = <String, IconData>{
  'saeule': Icons.museum_rounded,
  'tresor': Icons.lock_rounded,
  'note': Icons.music_note_rounded,
  'koffer': Icons.luggage_rounded,
  'brief': Icons.mail_rounded,
  'bahn': Icons.tram_rounded,
  'fisch': Icons.set_meal_rounded,
  'stempel': Icons.approval_rounded,
  'anker': Icons.anchor_rounded,
  'kette': Icons.diamond_rounded,
  'buch': Icons.menu_book_rounded,
  'brezel': Icons.bakery_dining_rounded,
  'licht': Icons.lightbulb_rounded,
  'stern': Icons.auto_awesome_rounded,
  'uhr': Icons.schedule_rounded,
  'rad': Icons.attractions_rounded,
  'zelt': Icons.festival_rounded,
  'geist': Icons.sentiment_very_dissatisfied_rounded,
  'schein': Icons.payments_rounded,
  'praline': Icons.cookie_rounded,
  'blitz': Icons.bolt_rounded,
  'blume': Icons.local_florist_rounded,
  'welle': Icons.pool_rounded,
  'melone': Icons.storefront_rounded,
};

/// Ein Haus bei Nacht, davor die Laterne mit dem Schild. [hell] zündet sie an, [huegel] setzt einen Haufen davor.
class Nachtbild extends StatelessWidget {
  const Nachtbild({super.key, required this.haus, required this.zeichen, this.hell, this.saat = 0});
  final String haus, zeichen;

  /// `null`, solange noch niemand draußen war.
  final bool? hell;
  final int saat;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final g = box.biggest, schild = g.height * 0.2;
      return AlsBild(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: Stack(
            children: [
              Positioned.fill(child: CustomPaint(painter: _Nachtmaler(Hausart.values.byName(haus), hell, saat))),
              // Das Schild hängt an der Laterne.
              Positioned(
                left: g.width * 0.15 + g.height * 0.045,
                top: g.height * 0.43,
                width: schild,
                height: schild,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: const Color(0xFFF6E3B4), borderRadius: BorderRadius.circular(schild * 0.16), border: Border.all(color: const Color(0xFF2B2411), width: math.max(1.5, schild * 0.05)), boxShadow: const [BoxShadow(color: Color(0x77000000), blurRadius: 4, offset: Offset(0, 2))]),
                  child: Icon(einsatzzeichen[zeichen] ?? Icons.place_rounded, size: schild * 0.72, color: const Color(0xFF2B2411)),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _Nachtmaler extends CustomPainter {
  const _Nachtmaler(this.art, this.hell, this.saat);
  final Hausart art;
  final bool? hell;
  final int saat;

  static const _wand = Color(0xFF1B2412), _kante = Color(0xFF2C3A1C), _licht = Color(0xFFFFD27A), _dunkel = Color(0xFF10160B);

  @override
  void paint(Canvas c, Size s) {
    final b = s.width, h = s.height, w = math.Random(art.index * 31 + saat);
    // Himmel mit Mond und ein paar Sternen.
    c.drawRect(Offset.zero & s, Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(0, h), const [Color(0xFF17241F), Color(0xFF3F5A3C), Color(0xFF8C9A56)], const [0, 0.62, 1]));
    for (var i = 0; i < 26; i++) {
      c.drawCircle(Offset(w.nextDouble() * b, w.nextDouble() * h * 0.5), 0.6 + w.nextDouble() * 1.1, Paint()..color = const Color(0xFFFFF2CC).withValues(alpha: 0.35 + w.nextDouble() * 0.5));
    }
    final mond = Offset(b * 0.84, h * 0.2);
    c
      ..drawCircle(mond, h * 0.2, Paint()..shader = ui.Gradient.radial(mond, h * 0.2, const [Color(0x55FFF0C0), Color(0x00FFF0C0)]))
      ..drawCircle(mond, h * 0.085, Paint()..color = const Color(0xFFFFF0C6))
      ..drawCircle(mond.translate(-h * 0.03, -h * 0.015), h * 0.075, Paint()..color = const Color(0x22A08A50));
    // Die Stadt dahinter.
    final hinten = Path()..moveTo(0, h * 0.86);
    var x = 0.0;
    while (x < b) {
      final breite = b * (0.05 + w.nextDouble() * 0.07), oben = h * (0.5 + w.nextDouble() * 0.16);
      hinten
        ..lineTo(x, oben)
        ..lineTo(x + breite * 0.5, oben - (w.nextBool() ? h * 0.05 : 0))
        ..lineTo(x + breite, oben);
      x += breite;
    }
    hinten
      ..lineTo(b, h * 0.86)
      ..close();
    c.drawPath(hinten, Paint()..color = const Color(0xFF33472E));
    // Das Haus steht rechts der Mitte, links ist Platz für die Laterne.
    final f = Rect.fromLTRB(b * 0.34, h * 0.2, b * 0.93, h * 0.84);
    switch (art) {
      case Hausart.saeulen:
        _saeulen(c, f);
      case Hausart.bahnhof:
        _bahnhof(c, f);
      case Hausart.hafen:
        _hafen(c, f, s);
      case Hausart.villa:
        _villa(c, f);
      case Hausart.turm:
        _turm(c, f, h);
      case Hausart.kirmes:
        _kirmes(c, f);
      case Hausart.fabrik:
        _fabrik(c, f);
      case Hausart.glashaus:
        _glashaus(c, f);
      case Hausart.uhr:
        _uhrturm(c, f);
      case Hausart.kuppel:
        _kuppel(c, f);
    }
    // Pflaster davor.
    c.drawRect(Rect.fromLTRB(0, h * 0.84, b, h), Paint()..shader = ui.Gradient.linear(Offset(0, h * 0.84), Offset(0, h), const [Color(0xFF222A17), Color(0xFF0F140A)]));
    final fuge = Paint()
      ..color = const Color(0x33C8CF9A)
      ..strokeWidth = 1;
    for (var i = 0; i < 4; i++) {
      final y = h * (0.865 + i * 0.036);
      c.drawLine(Offset(0, y), Offset(b, y), fuge);
      for (var k = 0; k < 16; k++) {
        final xx = b * (k + (i.isOdd ? 0.5 : 0)) / 15;
        c.drawLine(Offset(xx, y), Offset(xx - b * 0.006, y + h * 0.036), fuge);
      }
    }
    if (hell == false) malHuegel(c, Offset(b * 0.62, h * 0.965), h * 0.3, schaut: true);
    // Die Laterne vorn.
    final fuss = Offset(b * 0.15, h * 0.95);
    malLaterne(c, fuss, h * 0.74, an: hell != false, stark: hell == true);
    if (hell == false) c.drawRect(Offset.zero & s, Paint()..color = const Color(0x44060A04));
  }

  Paint get _w => Paint()..color = _wand;
  void _fenster(Canvas c, Rect r, {bool an = false}) {
    c.drawRect(r, Paint()..color = an ? _licht : _dunkel);
    c.drawRect(r, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1, r.width * 0.09)
      ..color = _kante);
  }

  void _saeulen(Canvas c, Rect f) {
    final b = f.width, h = f.height;
    c.drawPath(Path()..addPolygon([Offset(f.left, f.top + h * 0.34), Offset(f.center.dx, f.top + h * 0.06), Offset(f.right, f.top + h * 0.34)], true), _w);
    c.drawRect(Rect.fromLTRB(f.left + b * 0.02, f.top + h * 0.34, f.right - b * 0.02, f.top + h * 0.42), Paint()..color = _kante);
    c.drawRect(Rect.fromLTRB(f.left + b * 0.05, f.top + h * 0.42, f.right - b * 0.05, f.bottom), Paint()..color = _dunkel);
    c.drawRect(Rect.fromLTRB(f.center.dx - b * 0.08, f.top + h * 0.56, f.center.dx + b * 0.08, f.bottom), Paint()..shader = ui.Gradient.linear(f.topCenter, f.bottomCenter, const [Color(0xFFFFE2A0), Color(0xFFC98A34)]));
    for (var i = 0; i < 6; i++) {
      final x = f.left + b * (0.09 + i * 0.164);
      c
        ..drawRect(Rect.fromLTWH(x - b * 0.03, f.top + h * 0.42, b * 0.06, h * 0.5), Paint()..shader = ui.Gradient.linear(Offset(x - b * 0.03, 0), Offset(x + b * 0.03, 0), const [Color(0xFF3E4F29), Color(0xFF1B2412)]))
        ..drawRect(Rect.fromLTWH(x - b * 0.042, f.top + h * 0.42, b * 0.084, h * 0.03), Paint()..color = _kante);
    }
    for (var i = 0; i < 3; i++) {
      c.drawRect(Rect.fromLTRB(f.left - b * 0.01 * i, f.bottom - h * (0.08 - i * 0.027), f.right + b * 0.01 * i, f.bottom - h * (0.053 - i * 0.027)), Paint()..color = Color.lerp(_kante, const Color(0xFF55683A), i / 3)!);
    }
  }

  void _bahnhof(Canvas c, Rect f) {
    final b = f.width, h = f.height, bogen = Rect.fromLTRB(f.left, f.top + h * 0.2, f.right, f.bottom + h * 0.52);
    c.drawPath(verschneide(PathOperation.intersect, Path()..addOval(bogen), Path()..addRect(f)), _w);
    final innen = bogen.deflate(b * 0.05);
    final halle = verschneide(PathOperation.intersect, Path()..addOval(innen), Path()..addRect(Rect.fromLTRB(f.left, f.top, f.right, f.bottom)));
    c
      ..drawPath(halle, Paint()..shader = ui.Gradient.linear(Offset(0, f.top), Offset(0, f.bottom), const [Color(0xFF6D7A3C), Color(0xFFFFD98A)]))
      ..save()
      ..clipPath(halle);
    final strebe = Paint()
      ..color = _wand
      ..strokeWidth = b * 0.012;
    for (var i = -4; i <= 4; i++) {
      c.drawLine(Offset(f.center.dx, f.bottom + h * 0.2), Offset(f.center.dx + i * b * 0.16, f.top - h * 0.1), strebe);
    }
    for (var i = 1; i < 3; i++) {
      c.drawOval(innen.deflate(b * 0.12 * i), Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = b * 0.012
        ..color = _wand);
    }
    // Der Zug steht schon da.
    final zug = Rect.fromLTRB(f.center.dx - b * 0.1, f.top + h * 0.56, f.center.dx + b * 0.1, f.bottom);
    c
      ..drawRRect(RRect.fromRectAndCorners(zug, topLeft: Radius.circular(b * 0.05), topRight: Radius.circular(b * 0.05)), Paint()..color = _dunkel)
      ..drawRect(Rect.fromLTRB(zug.left + b * 0.03, zug.top + h * 0.06, zug.right - b * 0.03, zug.top + h * 0.17), Paint()..color = const Color(0xFF93A95B))
      ..drawCircle(Offset(zug.left + b * 0.045, zug.bottom - h * 0.09), b * 0.018, Paint()..color = _licht)
      ..drawCircle(Offset(zug.right - b * 0.045, zug.bottom - h * 0.09), b * 0.018, Paint()..color = _licht)
      ..restore();
    final uhr = Offset(f.center.dx, f.top + h * 0.17);
    c
      ..drawCircle(uhr, b * 0.055, Paint()..color = _kante)
      ..drawCircle(uhr, b * 0.043, Paint()..color = const Color(0xFFFFF0C6));
    final zeiger = Paint()
      ..color = _dunkel
      ..strokeWidth = b * 0.009;
    c
      ..drawLine(uhr, uhr.translate(0, -b * 0.034), zeiger)
      ..drawLine(uhr, uhr.translate(b * 0.004, -b * 0.026), zeiger);
  }

  void _hafen(Canvas c, Rect f, Size s) {
    final b = f.width, h = f.height;
    c.drawRect(Rect.fromLTRB(0, f.bottom - h * 0.18, s.width, f.bottom + h * 0.02), Paint()..shader = ui.Gradient.linear(Offset(0, f.bottom - h * 0.18), Offset(0, f.bottom), const [Color(0xFF6B8052), Color(0xFF22331F)]));
    // Der Kran.
    final eisen = Paint()
      ..color = _wand
      ..strokeWidth = b * 0.022
      ..strokeCap = StrokeCap.round;
    c
      ..drawLine(Offset(f.right - b * 0.16, f.bottom), Offset(f.right - b * 0.16, f.top + h * 0.1), eisen)
      ..drawLine(Offset(f.right - b * 0.05, f.top + h * 0.16), Offset(f.left + b * 0.42, f.top + h * 0.02), eisen)
      ..drawLine(Offset(f.left + b * 0.46, f.top + h * 0.03), Offset(f.left + b * 0.46, f.top + h * 0.42), eisen..strokeWidth = b * 0.008)
      ..drawRect(Rect.fromCenter(center: Offset(f.left + b * 0.46, f.top + h * 0.49), width: b * 0.13, height: h * 0.14), Paint()..color = const Color(0xFF7A5A2A));
    // Schuppen und Boot.
    c.drawRect(Rect.fromLTRB(f.right - b * 0.36, f.top + h * 0.5, f.right, f.bottom - h * 0.1), _w);
    c.drawPath(Path()..addPolygon([Offset(f.right - b * 0.39, f.top + h * 0.5), Offset(f.right - b * 0.18, f.top + h * 0.36), Offset(f.right + b * 0.03, f.top + h * 0.5)], true), Paint()..color = _kante);
    _fenster(c, Rect.fromLTWH(f.right - b * 0.3, f.top + h * 0.6, b * 0.09, h * 0.11), an: true);
    _fenster(c, Rect.fromLTWH(f.right - b * 0.14, f.top + h * 0.6, b * 0.09, h * 0.11));
    final rumpf = Path()
      ..moveTo(f.left - b * 0.04, f.bottom - h * 0.26)
      ..lineTo(f.left + b * 0.5, f.bottom - h * 0.26)
      ..quadraticBezierTo(f.left + b * 0.46, f.bottom - h * 0.06, f.left + b * 0.38, f.bottom - h * 0.05)
      ..lineTo(f.left + b * 0.06, f.bottom - h * 0.05)
      ..close();
    c
      ..drawPath(rumpf, Paint()..color = const Color(0xFF6E3524))
      ..drawRect(Rect.fromLTRB(f.left - b * 0.03, f.bottom - h * 0.26, f.left + b * 0.495, f.bottom - h * 0.225), Paint()..color = const Color(0xFFE8D6A4))
      ..drawRect(Rect.fromLTRB(f.left + b * 0.1, f.bottom - h * 0.43, f.left + b * 0.32, f.bottom - h * 0.26), _w);
    _fenster(c, Rect.fromLTWH(f.left + b * 0.14, f.bottom - h * 0.39, b * 0.06, h * 0.08), an: true);
    _fenster(c, Rect.fromLTWH(f.left + b * 0.23, f.bottom - h * 0.39, b * 0.06, h * 0.08), an: true);
  }

  void _villa(Canvas c, Rect f) {
    final b = f.width, h = f.height, haus = Rect.fromLTRB(f.left + b * 0.1, f.top + h * 0.36, f.right - b * 0.08, f.bottom);
    c.drawRect(haus, _w);
    c.drawPath(Path()..addPolygon([Offset(haus.left - b * 0.05, haus.top), Offset(haus.left + b * 0.12, f.top + h * 0.12), Offset(haus.right - b * 0.12, f.top + h * 0.12), Offset(haus.right + b * 0.05, haus.top)], true), Paint()..color = _kante);
    c.drawRect(Rect.fromLTWH(haus.right - b * 0.24, f.top, b * 0.07, h * 0.2), _w);
    // Der Erkerturm.
    final turm = Rect.fromLTRB(haus.left - b * 0.06, f.top + h * 0.26, haus.left + b * 0.16, f.bottom);
    c
      ..drawRect(turm, Paint()..color = const Color(0xFF243018))
      ..drawPath(Path()..addPolygon([Offset(turm.left - b * 0.02, turm.top), Offset(turm.center.dx, f.top - h * 0.08), Offset(turm.right + b * 0.02, turm.top)], true), Paint()..color = const Color(0xFF3B4C24));
    _fenster(c, Rect.fromLTWH(turm.left + b * 0.06, turm.top + h * 0.09, b * 0.1, h * 0.13), an: true);
    for (var i = 0; i < 4; i++) {
      final x = haus.left + b * (0.24 + i * 0.145);
      _fenster(c, Rect.fromLTWH(x, haus.top + h * 0.08, b * 0.085, h * 0.14), an: i == 2);
      if (i != 1) _fenster(c, Rect.fromLTWH(x, haus.top + h * 0.33, b * 0.085, h * 0.16), an: i == 0);
    }
    c.drawRRect(RRect.fromRectAndCorners(Rect.fromLTRB(haus.left + b * 0.375, haus.top + h * 0.34, haus.left + b * 0.485, f.bottom), topLeft: const Radius.circular(20), topRight: const Radius.circular(20)), Paint()..color = const Color(0xFFB6833A));
    // Hecke davor.
    for (var i = 0; i < 9; i++) {
      c.drawCircle(Offset(f.right - b * 0.36 + i * b * 0.05, f.bottom - h * 0.02), b * 0.045, Paint()..color = const Color(0xFF16200E));
    }
  }

  void _turm(Canvas c, Rect f, double hoehe) {
    final b = f.width, h = f.height, x = f.center.dx + b * 0.06;
    // Der Lichtkegel geht nach links über die Stadt.
    c.drawPath(Path()..addPolygon([Offset(x, f.top + h * 0.08), Offset(f.left - b * 0.5, f.top - h * 0.1), Offset(f.left - b * 0.5, f.top + h * 0.34)], true), Paint()..shader = ui.Gradient.linear(Offset(x, 0), Offset(f.left - b * 0.45, 0), const [Color(0x99FFE9A8), Color(0x00FFE9A8)]));
    final fels = Path()
      ..moveTo(f.left + b * 0.08, f.bottom)
      ..quadraticBezierTo(x - b * 0.3, f.bottom - h * 0.24, x - b * 0.16, f.bottom - h * 0.26)
      ..lineTo(x + b * 0.18, f.bottom - h * 0.25)
      ..quadraticBezierTo(x + b * 0.36, f.bottom - h * 0.16, f.right + b * 0.04, f.bottom)
      ..close();
    c.drawPath(fels, Paint()..color = const Color(0xFF16200E));
    final schaft = Path()..addPolygon([Offset(x - b * 0.12, f.bottom - h * 0.2), Offset(x - b * 0.075, f.top + h * 0.17), Offset(x + b * 0.075, f.top + h * 0.17), Offset(x + b * 0.12, f.bottom - h * 0.2)], true);
    c
      ..drawPath(schaft, Paint()..shader = ui.Gradient.linear(Offset(x - b * 0.12, 0), Offset(x + b * 0.12, 0), const [Color(0xFF6B7A48), Color(0xFF1F2A14)]))
      ..save()
      ..clipPath(schaft);
    for (var i = 0; i < 3; i++) {
      c.drawRect(Rect.fromLTWH(x - b * 0.2, f.top + h * (0.24 + i * 0.2), b * 0.4, h * 0.09), Paint()..color = const Color(0xFF7A3420));
    }
    c
      ..restore()
      ..drawRect(Rect.fromLTRB(x - b * 0.11, f.top + h * 0.14, x + b * 0.11, f.top + h * 0.175), Paint()..color = _kante)
      ..drawRect(Rect.fromLTRB(x - b * 0.06, f.top + h * 0.02, x + b * 0.06, f.top + h * 0.14), Paint()..color = const Color(0xFFFFEFB8))
      ..drawPath(Path()..addPolygon([Offset(x - b * 0.085, f.top + h * 0.025), Offset(x, f.top - h * 0.1), Offset(x + b * 0.085, f.top + h * 0.025)], true), Paint()..color = _wand)
      ..drawCircle(Offset(x, f.top + h * 0.08), h * 0.18, Paint()..shader = ui.Gradient.radial(Offset(x, f.top + h * 0.08), h * 0.18, const [Color(0x88FFF0B8), Color(0x00FFF0B8)]));
    _fenster(c, Rect.fromLTWH(x - b * 0.025, f.top + h * 0.46, b * 0.05, h * 0.08), an: true);
    c.drawRRect(RRect.fromRectAndCorners(Rect.fromLTRB(x - b * 0.04, f.bottom - h * 0.36, x + b * 0.04, f.bottom - h * 0.21), topLeft: const Radius.circular(12), topRight: const Radius.circular(12)), Paint()..color = _dunkel);
  }

  /// Das Rathaus mit dem Turm darauf. Das Zifferblatt ist von überall zu sehen.
  void _uhrturm(Canvas c, Rect f) {
    final b = f.width, h = f.height, x = f.center.dx + b * 0.04;
    final haus = Rect.fromLTRB(x - b * 0.38, f.top + h * 0.58, x + b * 0.38, f.bottom);
    c
      ..drawPath(Path()..addPolygon([haus.topLeft.translate(-b * 0.03, 0), Offset(haus.left + b * 0.08, haus.top - h * 0.12), Offset(haus.right - b * 0.08, haus.top - h * 0.12), haus.topRight.translate(b * 0.03, 0)], true), Paint()..color = _kante)
      ..drawRect(haus, _w);
    for (var i = 0; i < 6; i++) {
      if (i == 2 || i == 3) continue;
      for (var r = 0; r < 2; r++) {
        _fenster(c, Rect.fromLTWH(haus.left + haus.width * (0.06 + i * 0.158), haus.top + h * (0.06 + r * 0.17), haus.width * 0.085, h * 0.1), an: (i + r).isOdd);
      }
    }
    final turm = Rect.fromLTRB(x - b * 0.115, f.top + h * 0.06, x + b * 0.115, f.bottom), ziffern = Offset(x, f.top + h * 0.24), r = b * 0.088;
    c
      ..drawRect(turm, Paint()..shader = ui.Gradient.linear(turm.centerLeft, turm.centerRight, const [Color(0xFF55643A), Color(0xFF1F2A14)]))
      ..drawRect(Rect.fromLTRB(turm.left - b * 0.018, turm.top - h * 0.02, turm.right + b * 0.018, turm.top + h * 0.025), Paint()..color = _kante)
      ..drawRect(Rect.fromLTRB(turm.left - b * 0.012, f.top + h * 0.43, turm.right + b * 0.012, f.top + h * 0.455), Paint()..color = _kante)
      ..drawPath(Path()..addPolygon([Offset(turm.left - b * 0.01, turm.top - h * 0.02), Offset(x, f.top - h * 0.24), Offset(turm.right + b * 0.01, turm.top - h * 0.02)], true), Paint()..color = const Color(0xFF7A3420))
      ..drawCircle(Offset(x, f.top - h * 0.25), h * 0.016, Paint()..color = _licht)
      ..drawCircle(ziffern, r * 2.1, Paint()..shader = ui.Gradient.radial(ziffern, r * 2.1, const [Color(0x88FFF0B8), Color(0x00FFF0B8)]))
      ..drawCircle(ziffern, r, Paint()..color = const Color(0xFFFFEFB8))
      ..drawCircle(ziffern, r, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.14
        ..color = const Color(0xFF8A6A2E));
    final zeiger = Paint()
      ..color = const Color(0xFF2B2411)
      ..strokeWidth = r * 0.13
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 12; i++) {
      final a = Offset.fromDirection(i * math.pi / 6);
      c.drawLine(ziffern + a * r * 0.74, ziffern + a * r * 0.84, zeiger..strokeWidth = r * 0.07);
    }
    c
      ..drawLine(ziffern, ziffern + Offset.fromDirection(-math.pi / 2 - 0.12) * r * 0.66, zeiger..strokeWidth = r * 0.1)
      ..drawLine(ziffern, ziffern + Offset.fromDirection(-math.pi / 2 - 0.55) * r * 0.46, zeiger..strokeWidth = r * 0.14);
    for (final dx in const [-0.045, 0.045]) {
      _fenster(c, Rect.fromCenter(center: Offset(x + b * dx, f.top + h * 0.56), width: b * 0.04, height: h * 0.13), an: true);
    }
    c.drawRRect(RRect.fromRectAndCorners(Rect.fromLTRB(x - b * 0.055, f.bottom - h * 0.24, x + b * 0.055, f.bottom), topLeft: Radius.circular(b * 0.055), topRight: Radius.circular(b * 0.055)), Paint()..color = _dunkel);
  }

  /// Die Sternwarte auf ihrem Hügel, der Spalt in der Kuppel steht offen.
  void _kuppel(Canvas c, Rect f) {
    final b = f.width, h = f.height, x = f.center.dx + b * 0.06, unten = f.bottom - h * 0.18, r = b * 0.2;
    c.drawPath(
      Path()
        ..moveTo(f.left - b * 0.04, f.bottom)
        ..quadraticBezierTo(x - b * 0.34, unten - h * 0.02, x - b * 0.22, unten)
        ..lineTo(x + b * 0.24, unten)
        ..quadraticBezierTo(x + b * 0.34, unten + h * 0.02, f.right + b * 0.06, f.bottom)
        ..close(),
      Paint()..color = const Color(0xFF16200E),
    );
    final trommel = Rect.fromLTRB(x - r, f.top + h * 0.42, x + r, unten), m = Offset(x, trommel.top), kuppel = Path()
      ..moveTo(x - r * 1.04, m.dy)
      ..arcToPoint(Offset(x + r * 1.04, m.dy), radius: Radius.circular(r * 1.04))
      ..close();
    c
      ..drawRect(trommel, Paint()..shader = ui.Gradient.linear(trommel.centerLeft, trommel.centerRight, const [Color(0xFF55643A), Color(0xFF1B2412)]))
      ..drawPath(kuppel, Paint()..shader = ui.Gradient.radial(m.translate(-r * 0.4, -r * 0.6), r * 1.7, const [Color(0xFF9FB07A), Color(0xFF3B4A28)]))
      ..save()
      ..clipPath(kuppel);
    // Der Spalt, darin Licht, und das Fernrohr schaut heraus.
    final spalt = Path()..addPolygon([m.translate(r * 0.04, 0), m.translate(r * 0.3, -r * 1.2), m.translate(r * 0.72, -r * 1.1), m.translate(r * 0.5, 0)], true);
    c
      ..drawPath(spalt, Paint()..color = const Color(0xFFFFD27A))
      ..restore()
      ..save()
      ..translate(m.dx + r * 0.26, m.dy - r * 0.18)
      ..rotate(-0.98)
      ..drawRect(Rect.fromLTRB(0, -r * 0.13, r * 1.0, r * 0.13), Paint()..color = const Color(0xFF26301A))
      ..drawRect(Rect.fromLTRB(r * 0.96, -r * 0.18, r * 1.42, r * 0.18), Paint()..color = const Color(0xFF7A3420))
      ..drawRect(Rect.fromLTRB(r * 1.38, -r * 0.2, r * 1.46, r * 0.2), Paint()..color = const Color(0xFFE0A94A))
      ..restore()
      ..drawRect(Rect.fromLTRB(x - r * 1.1, m.dy - h * 0.012, x + r * 1.1, m.dy + h * 0.025), Paint()..color = _kante);
    for (final (i, dx) in const [-0.66, -0.3, 0.3, 0.66].indexed) {
      _fenster(c, Rect.fromCenter(center: Offset(x + r * dx, trommel.top + trommel.height * 0.36), width: r * 0.2, height: trommel.height * 0.3), an: i != 1);
    }
    c.drawRRect(RRect.fromRectAndCorners(Rect.fromLTRB(x - r * 0.16, unten - trommel.height * 0.5, x + r * 0.16, unten), topLeft: Radius.circular(r * 0.16), topRight: Radius.circular(r * 0.16)), Paint()..color = _dunkel);
  }

  void _kirmes(Canvas c, Rect f) {
    final b = f.width, h = f.height, r = h * 0.44, m = Offset(f.left + b * 0.6, f.top + h * 0.42);
    final eisen = Paint()
      ..color = const Color(0xFF55683A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = h * 0.018;
    c
      ..drawLine(m, Offset(m.dx - r * 0.55, f.bottom), eisen)
      ..drawLine(m, Offset(m.dx + r * 0.55, f.bottom), eisen)
      ..drawCircle(m, r, eisen)
      ..drawCircle(m, r * 0.86, eisen..strokeWidth = h * 0.008);
    const farben = [Color(0xFFE0603A), Color(0xFFF2B84B), Color(0xFF7FB58A), Color(0xFFE9A88A)];
    for (var i = 0; i < 12; i++) {
      final a = i * math.pi / 6 + 0.2, p = m + Offset(math.cos(a), math.sin(a)) * r;
      c
        ..drawLine(m, p, eisen)
        ..drawRRect(RRect.fromRectAndCorners(Rect.fromCenter(center: p.translate(0, h * 0.045), width: h * 0.085, height: h * 0.06), bottomLeft: Radius.circular(h * 0.03), bottomRight: Radius.circular(h * 0.03)), Paint()..color = farben[i % 4])
        ..drawCircle(p, h * 0.014, Paint()..color = _licht);
    }
    // Das Zelt daneben.
    final z = Rect.fromLTRB(f.left - b * 0.02, f.top + h * 0.5, f.left + b * 0.36, f.bottom);
    for (var i = 0; i < 6; i++) {
      final x0 = z.left + z.width * i / 6, x1 = z.left + z.width * (i + 1) / 6;
      c.drawPath(Path()..addPolygon([Offset(z.center.dx, z.top), Offset(x0, z.top + z.height * 0.46), Offset(x0 + (x0 - z.center.dx) * -0.06, z.bottom), Offset(x1 + (x1 - z.center.dx) * -0.06, z.bottom), Offset(x1, z.top + z.height * 0.46)], true), Paint()..color = i.isEven ? const Color(0xFFA63C24) : const Color(0xFFEBD9A6));
    }
    c.drawPath(Path()..addPolygon([Offset(z.center.dx, z.top), Offset(z.center.dx, z.top - h * 0.14), Offset(z.center.dx + b * 0.07, z.top - h * 0.1), Offset(z.center.dx, z.top - h * 0.06)], true), Paint()..color = const Color(0xFFF2B84B));
    c.drawPath(Path()..addPolygon([Offset(z.center.dx, z.top + z.height * 0.5), Offset(z.center.dx - b * 0.05, z.bottom), Offset(z.center.dx + b * 0.05, z.bottom)], true), Paint()..color = _licht);
  }

  void _fabrik(Canvas c, Rect f) {
    final b = f.width, h = f.height, oben = f.top + h * 0.42;
    for (final (x, y) in const [(0.12, 0.02), (0.26, 0.14)]) {
      final schlot = Rect.fromLTRB(f.left + b * x, f.top + h * y, f.left + b * (x + 0.075), f.bottom);
      c
        ..drawRect(schlot, Paint()..shader = ui.Gradient.linear(schlot.topLeft, schlot.topRight, const [Color(0xFF55683A), Color(0xFF1B2412)]))
        ..drawRect(Rect.fromLTRB(schlot.left - b * 0.01, schlot.top, schlot.right + b * 0.01, schlot.top + h * 0.04), Paint()..color = _dunkel);
      // Eine einzige Wolke je Schlot.
      final rauch = Path();
      for (var i = 0; i < 4; i++) {
        rauch.addOval(Rect.fromCircle(center: Offset(schlot.center.dx + b * 0.03 * i, schlot.top - h * (0.04 + 0.045 * i)), radius: h * (0.035 + 0.014 * i)));
      }
      c.drawPath(rauch, Paint()..color = const Color(0x55E6E8C8));
    }
    final dach = Path()..moveTo(f.left, oben + h * 0.12);
    for (var i = 0; i < 4; i++) {
      final x = f.left + b * i * 0.25;
      dach
        ..lineTo(x, oben - h * 0.06)
        ..lineTo(x + b * 0.25, oben + h * 0.12);
    }
    dach
      ..lineTo(f.right, f.bottom)
      ..lineTo(f.left, f.bottom)
      ..close();
    c.drawPath(dach, _w);
    for (var i = 0; i < 4; i++) {
      final x = f.left + b * i * 0.25;
      c.drawPath(Path()..addPolygon([Offset(x + b * 0.015, oben), Offset(x + b * 0.015, oben + h * 0.1), Offset(x + b * 0.14, oben + h * 0.1)], true), Paint()..color = i.isEven ? _licht : const Color(0xFF93A95B));
    }
    for (var i = 0; i < 7; i++) {
      _fenster(c, Rect.fromLTWH(f.left + b * (0.05 + i * 0.133), oben + h * 0.2, b * 0.09, h * 0.12), an: i % 3 == 1);
    }
    c.drawRect(Rect.fromLTRB(f.center.dx - b * 0.1, f.bottom - h * 0.2, f.center.dx + b * 0.1, f.bottom), Paint()..color = _dunkel);
    for (var i = 0; i < 4; i++) {
      c.drawRect(Rect.fromLTWH(f.center.dx - b * 0.09, f.bottom - h * (0.18 - i * 0.045), b * 0.18, h * 0.012), Paint()..color = _kante);
    }
  }

  void _glashaus(Canvas c, Rect f) {
    final b = f.width, h = f.height, wand = f.top + h * 0.5;
    final huelle = Path()
      ..moveTo(f.left, f.bottom)
      ..lineTo(f.left, wand)
      ..quadraticBezierTo(f.left + b * 0.02, f.top + h * 0.34, f.left + b * 0.26, f.top + h * 0.34)
      ..quadraticBezierTo(f.left + b * 0.28, f.top + h * 0.02, f.center.dx, f.top)
      ..quadraticBezierTo(f.right - b * 0.28, f.top + h * 0.02, f.right - b * 0.26, f.top + h * 0.34)
      ..quadraticBezierTo(f.right - b * 0.02, f.top + h * 0.34, f.right, wand)
      ..lineTo(f.right, f.bottom)
      ..close();
    c
      ..drawPath(huelle, Paint()..shader = ui.Gradient.linear(f.topCenter, f.bottomCenter, const [Color(0xFF7F9A5A), Color(0xFFFFE09A)]))
      ..save()
      ..clipPath(huelle);
    // Palmen und Blätter als Schatten.
    final blatt = Paint()
      ..color = const Color(0xFF2B4A24)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = b * 0.018;
    for (final (x, y, g) in const [(0.5, 0.42, 0.2), (0.2, 0.66, 0.13), (0.8, 0.64, 0.14)]) {
      final oben = Offset(f.left + b * x, f.top + h * y);
      c.drawLine(Offset(oben.dx + b * 0.02, f.bottom), oben, blatt);
      for (var i = 0; i < 7; i++) {
        final a = math.pi * (1 + i / 6);
        c.drawPath(Path()
          ..moveTo(oben.dx, oben.dy)
          ..quadraticBezierTo(oben.dx + math.cos(a) * b * g * 0.6, oben.dy + math.sin(a) * h * g * 0.9 - h * 0.05, oben.dx + math.cos(a) * b * g, oben.dy + math.sin(a) * h * g * 0.4 + h * 0.06), blatt);
      }
    }
    final sprosse = Paint()
      ..color = _wand
      ..strokeWidth = b * 0.011;
    for (var i = 1; i < 12; i++) {
      c.drawLine(Offset(f.left + b * i / 12, f.top), Offset(f.left + b * i / 12, f.bottom), sprosse);
    }
    for (final y in const [0.34, 0.5, 0.75]) {
      c.drawLine(Offset(f.left, f.top + h * y), Offset(f.right, f.top + h * y), sprosse);
    }
    c
      ..restore()
      ..drawPath(huelle, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = b * 0.02
        ..color = _wand)
      ..drawRect(Rect.fromLTRB(f.left - b * 0.01, f.bottom - h * 0.07, f.right + b * 0.01, f.bottom), _w);
  }

  @override
  bool shouldRepaint(_Nachtmaler alt) => alt.art != art || alt.hell != hell || alt.saat != saat;
}

/// Eine Gaslaterne mit dem Fuß bei [fuss]. [an] brennt sie, [stark] mit Hof bis aufs Pflaster.
void malLaterne(Canvas c, Offset fuss, double h, {required bool an, bool stark = false, double? weit, Color eisen = const Color(0xFF0E130A)}) {
  const kante = Color(0xFF6B8046);
  final kopf = Offset(fuss.dx, fuss.dy - h * 0.86), b = h * 0.17;
  if (an) {
    final hof = h * (weit ?? (stark ? 0.62 : 0.34));
    c.drawCircle(kopf, hof, Paint()..shader = ui.Gradient.radial(kopf, hof, [Color(stark ? 0x99FFDF90 : 0x66FFDF90), const Color(0x00FFDF90)]));
    if (stark) c.drawOval(Rect.fromCenter(center: fuss, width: h * 1.1, height: h * 0.16), Paint()..shader = ui.Gradient.radial(fuss, h * 0.55, const [Color(0x88FFD98A), Color(0x00FFD98A)]));
  }
  final stange = Paint()..color = eisen;
  c
    ..drawRect(Rect.fromLTRB(fuss.dx - h * 0.014, kopf.dy + h * 0.09, fuss.dx + h * 0.014, fuss.dy), stange)
    ..drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: fuss.translate(0, -h * 0.015), width: h * 0.12, height: h * 0.03), Radius.circular(h * 0.01)), stange)
    ..drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: fuss.translate(0, -h * 0.05), width: h * 0.075, height: h * 0.06), Radius.circular(h * 0.01)), stange)
    ..drawRect(Rect.fromCenter(center: Offset(fuss.dx, kopf.dy + h * 0.14), width: h * 0.2, height: h * 0.014), stange);
  final glas = Path()..addPolygon([Offset(kopf.dx - b * 0.55, kopf.dy - h * 0.055), Offset(kopf.dx + b * 0.55, kopf.dy - h * 0.055), Offset(kopf.dx + b * 0.34, kopf.dy + h * 0.09), Offset(kopf.dx - b * 0.34, kopf.dy + h * 0.09)], true);
  c
    ..drawPath(glas, Paint()..shader = ui.Gradient.radial(kopf.translate(0, h * 0.02), h * 0.11, an ? const [Color(0xFFFFFBE8), Color(0xFFFFC04E)] : const [Color(0xFF48563A), Color(0xFF232C18)]))
    ..drawPath(glas, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = h * 0.013
      ..color = eisen)
    ..drawLine(Offset(kopf.dx, kopf.dy - h * 0.055), Offset(kopf.dx, kopf.dy + h * 0.09), Paint()
      ..strokeWidth = h * 0.009
      ..color = eisen)
    ..drawPath(Path()..addPolygon([Offset(kopf.dx - b * 0.68, kopf.dy - h * 0.055), Offset(kopf.dx - b * 0.2, kopf.dy - h * 0.12), Offset(kopf.dx + b * 0.2, kopf.dy - h * 0.12), Offset(kopf.dx + b * 0.68, kopf.dy - h * 0.055)], true), stange)
    ..drawCircle(Offset(kopf.dx, kopf.dy - h * 0.13), h * 0.018, stange)
    ..drawLine(Offset(kopf.dx - b * 0.5, kopf.dy - h * 0.068), Offset(kopf.dx - b * 0.16, kopf.dy - h * 0.112), Paint()
      ..strokeWidth = h * 0.008
      ..color = kante);
}

/// Ein Erdhaufen, unten in der Mitte bei [fuss]. Mit [schaut] sieht der Maulwurf heraus.
void malHuegel(Canvas c, Offset fuss, double breite, {bool schaut = false}) {
  final b = breite, h = b * 0.36, w = math.Random(5);
  if (schaut) malMaulwurf(c, Offset(fuss.dx, fuss.dy - h * 1.02), b * 0.46, pfoten: false);
  final haufen = Path()
    ..moveTo(fuss.dx - b * 0.5, fuss.dy)
    ..quadraticBezierTo(fuss.dx - b * 0.34, fuss.dy - h * 0.55, fuss.dx - b * 0.2, fuss.dy - h * 0.72)
    ..quadraticBezierTo(fuss.dx, fuss.dy - h * (schaut ? 0.62 : 1.1), fuss.dx + b * 0.2, fuss.dy - h * 0.72)
    ..quadraticBezierTo(fuss.dx + b * 0.36, fuss.dy - h * 0.5, fuss.dx + b * 0.5, fuss.dy)
    ..close();
  c
    ..drawPath(haufen, Paint()..shader = ui.Gradient.linear(Offset(fuss.dx, fuss.dy - h), fuss, const [Color(0xFF8A6238), Color(0xFF3E2915)]))
    ..save()
    ..clipPath(haufen);
  for (var i = 0; i < 26; i++) {
    c.drawCircle(Offset(fuss.dx + (w.nextDouble() - 0.5) * b, fuss.dy - w.nextDouble() * h), b * (0.012 + w.nextDouble() * 0.02), Paint()..color = (i.isEven ? const Color(0xFFB98A54) : const Color(0xFF2A1B0D)).withValues(alpha: 0.6));
  }
  c.restore();
  if (!schaut) return;
  for (final s in const [-1.0, 1.0]) {
    malPfote(c, Offset(fuss.dx + s * b * 0.21, fuss.dy - h * 0.66), b * 0.46);
  }
}

/// Eine Grabschaufel mit drei Krallen, [g] ist die Breite des Kopfs dazu.
void malPfote(Canvas c, Offset wo, double g) {
  c.drawOval(Rect.fromCenter(center: wo, width: g * 0.3, height: g * 0.22), Paint()..color = const Color(0xFFF0A08C));
  for (var i = -1; i <= 1; i++) {
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: wo.translate(i * g * 0.085, g * 0.09), width: g * 0.05, height: g * 0.12), Radius.circular(g * 0.025)), Paint()..color = const Color(0xFFFFE9D6));
  }
}

/// Der Maulwurf von vorn: Hut, runde Brille, rosa Nase. [mitte] ist die Nase, [g] die Breite des Kopfs.
void malMaulwurf(Canvas c, Offset mitte, double g, {bool pfoten = true}) {
  final m = mitte;
  const fell = Color(0xFF3A3038), fellHell = Color(0xFF6B5A68), rosa = Color(0xFFF0A08C), rosaDunkel = Color(0xFFB9604F);
  final kopf = Path()
    ..moveTo(m.dx - g * 0.5, m.dy + g * 0.62)
    ..cubicTo(m.dx - g * 0.58, m.dy - g * 0.1, m.dx - g * 0.36, m.dy - g * 0.52, m.dx, m.dy - g * 0.54)
    ..cubicTo(m.dx + g * 0.36, m.dy - g * 0.52, m.dx + g * 0.58, m.dy - g * 0.1, m.dx + g * 0.5, m.dy + g * 0.62)
    ..close();
  c.drawPath(kopf, Paint()..shader = ui.Gradient.radial(m.translate(-g * 0.12, -g * 0.24), g * 0.8, const [fellHell, fell]));
  // Schnauze.
  final schnauze = Path()
    ..moveTo(m.dx - g * 0.27, m.dy + g * 0.02)
    ..quadraticBezierTo(m.dx - g * 0.12, m.dy - g * 0.16, m.dx, m.dy - g * 0.16)
    ..quadraticBezierTo(m.dx + g * 0.12, m.dy - g * 0.16, m.dx + g * 0.27, m.dy + g * 0.02)
    ..quadraticBezierTo(m.dx + g * 0.2, m.dy + g * 0.26, m.dx, m.dy + g * 0.28)
    ..quadraticBezierTo(m.dx - g * 0.2, m.dy + g * 0.26, m.dx - g * 0.27, m.dy + g * 0.02)
    ..close();
  c.drawPath(schnauze, Paint()..color = const Color(0xFF85727F));
  final bart = Paint()
    ..color = const Color(0xAAF3E6D8)
    ..strokeWidth = g * 0.012
    ..strokeCap = StrokeCap.round;
  for (final s in const [-1.0, 1.0]) {
    for (var i = 0; i < 3; i++) {
      c.drawLine(m.translate(s * g * 0.17, g * (0.05 + i * 0.045)), m.translate(s * g * 0.42, g * (-0.01 + i * 0.09)), bart);
    }
  }
  c
    ..drawOval(Rect.fromCenter(center: m, width: g * 0.25, height: g * 0.19), Paint()..shader = ui.Gradient.radial(m.translate(-g * 0.04, -g * 0.04), g * 0.17, const [Color(0xFFFFC9B8), rosa]))
    ..drawOval(Rect.fromCenter(center: m.translate(-g * 0.045, g * 0.02), width: g * 0.04, height: g * 0.05), Paint()..color = rosaDunkel)
    ..drawOval(Rect.fromCenter(center: m.translate(g * 0.045, g * 0.02), width: g * 0.04, height: g * 0.05), Paint()..color = rosaDunkel)
    ..drawArc(Rect.fromCenter(center: m.translate(0, g * 0.12), width: g * 0.2, height: g * 0.13), 0.25, math.pi - 0.5, false, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = g * 0.018
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFF2A2028));
  // Die Brille macht die Augen größer, als sie sind.
  for (final s in const [-1.0, 1.0]) {
    final a = m.translate(s * g * 0.19, -g * 0.2);
    c
      ..drawCircle(a, g * 0.135, Paint()..color = const Color(0xFFE9F0DA))
      ..drawCircle(a.translate(g * 0.02, g * 0.015), g * 0.055, Paint()..color = const Color(0xFF1C151B))
      ..drawCircle(a.translate(g * 0.038, -g * 0.006), g * 0.018, Paint()..color = const Color(0xFFFFFFFF))
      ..drawCircle(a, g * 0.135, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = g * 0.03
        ..color = const Color(0xFFD9A03E));
  }
  c.drawLine(m.translate(-g * 0.06, -g * 0.21), m.translate(g * 0.06, -g * 0.21), Paint()
    ..strokeWidth = g * 0.03
    ..color = const Color(0xFFD9A03E));
  // Der Hut.
  final krempe = Rect.fromCenter(center: m.translate(0, -g * 0.4), width: g * 1.02, height: g * 0.17);
  final krone = Path()
    ..moveTo(m.dx - g * 0.31, m.dy - g * 0.42)
    ..quadraticBezierTo(m.dx - g * 0.3, m.dy - g * 0.78, m.dx - g * 0.12, m.dy - g * 0.76)
    ..quadraticBezierTo(m.dx, m.dy - g * 0.7, m.dx + g * 0.12, m.dy - g * 0.76)
    ..quadraticBezierTo(m.dx + g * 0.3, m.dy - g * 0.78, m.dx + g * 0.31, m.dy - g * 0.42)
    ..close();
  c
    ..drawPath(krone, Paint()..shader = ui.Gradient.linear(m.translate(-g * 0.3, 0), m.translate(g * 0.3, 0), const [Color(0xFFB07A3C), Color(0xFF6C4420)]))
    ..save()
    ..clipPath(krone)
    ..drawRect(Rect.fromLTRB(m.dx - g * 0.4, m.dy - g * 0.53, m.dx + g * 0.4, m.dy - g * 0.42), Paint()..color = const Color(0xFF3A2412))
    ..restore()
    ..drawOval(krempe, Paint()..shader = ui.Gradient.linear(krempe.topCenter, krempe.bottomCenter, const [Color(0xFFB9824A), Color(0xFF6C4420)]));
  if (!pfoten) return;
  for (final s in const [-1.0, 1.0]) {
    malPfote(c, m.translate(s * g * 0.5, g * 0.44), g);
  }
}

/// Nur der Maulwurf, für Karten und Seitenköpfe.
class Maulwurfkopf extends StatelessWidget {
  const Maulwurfkopf({super.key, required this.groesse, this.huegel = false});
  final double groesse;
  final bool huegel;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(child: AlsBild(child: CustomPaint(size: Size(groesse, groesse), painter: _Kopfmaler(huegel))));
}

class _Kopfmaler extends CustomPainter {
  const _Kopfmaler(this.huegel);
  final bool huegel;
  @override
  void paint(Canvas c, Size s) => huegel ? malHuegel(c, Offset(s.width / 2, s.height * 0.96), s.width * 1.0, schaut: true) : malMaulwurf(c, Offset(s.width / 2, s.height * 0.6), s.width * 0.74);
  @override
  bool shouldRepaint(_Kopfmaler alt) => alt.huegel != huegel;
}

/// Nur die Laterne, für Karten und Seitenköpfe.
class Laternenkopf extends StatelessWidget {
  const Laternenkopf({super.key, required this.groesse, this.an = true});
  final double groesse;
  final bool an;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(child: AlsBild(child: CustomPaint(size: Size(groesse, groesse), painter: _Lampenmaler(an))));
}

class _Lampenmaler extends CustomPainter {
  const _Lampenmaler(this.an);
  final bool an;
  @override
  void paint(Canvas c, Size s) {
    c
      ..save()
      ..clipRect(Offset.zero & s);
    // Nur der Kopf der Laterne, groß.
    malLaterne(c, Offset(s.width / 2, s.height * 2.55), s.height * 2.42, an: an, weit: 0.2, eisen: const Color(0xFF3E4C28));
    c.restore();
  }

  @override
  bool shouldRepaint(_Lampenmaler alt) => alt.an != an;
}

/// Das Büro bei Nacht: Schreibtisch mit grüner Lampe und Telefon, davor Hügel im Parkett. Aus einem schaut jemand heraus.
class Parkettmaler extends CustomPainter {
  const Parkettmaler({this.schaut = true});

  /// Ob jemand aus dem großen Hügel schaut.
  final bool schaut;

  @override
  void paint(Canvas c, Size s) {
    final b = s.width, h = s.height, boden = h * 0.6;
    // Tapete mit Streifen, die Täfelung darunter.
    c.drawRect(Rect.fromLTRB(0, 0, b, boden), Paint()..shader = ui.Gradient.radial(Offset(b * 0.34, h * 0.3), b * 0.7, const [Color(0xFF6F7F33), Color(0xFF333F18), Color(0xFF161C0B)], const [0, 0.5, 1]));
    for (var x = 0.0; x < b; x += h * 0.09) {
      c.drawRect(Rect.fromLTWH(x, 0, h * 0.022, boden), Paint()..color = const Color(0x14FFE9B0));
    }
    c
      ..drawRect(Rect.fromLTRB(0, boden * 0.72, b, boden), Paint()..color = const Color(0xFF3A2614))
      ..drawRect(Rect.fromLTRB(0, boden * 0.72, b, boden * 0.745), Paint()..color = const Color(0xFF6B4A2A));
    for (var x = h * 0.05; x < b; x += h * 0.24) {
      c.drawRect(Rect.fromLTWH(x, boden * 0.79, h * 0.18, boden * 0.17), Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = h * 0.008
        ..color = const Color(0xFF55391F));
    }
    // Das Fenster zur Stadt.
    final fenster = Rect.fromLTRB(b * 0.66, h * 0.07, b * 0.9, boden * 0.66);
    c
      ..drawRect(fenster.inflate(h * 0.025), Paint()..color = const Color(0xFF55391F))
      ..drawRect(fenster, Paint()..shader = ui.Gradient.linear(fenster.topCenter, fenster.bottomCenter, const [Color(0xFF17302A), Color(0xFF5E7A4C)]))
      ..save()
      ..clipRect(fenster)
      ..drawCircle(Offset(fenster.right - fenster.width * 0.28, fenster.top + fenster.height * 0.28), h * 0.055, Paint()..color = const Color(0xFFFFF0C6));
    final w = math.Random(4);
    for (var i = 0; i < 7; i++) {
      final x = fenster.left + fenster.width * i / 6.5, oben = fenster.bottom - fenster.height * (0.2 + w.nextDouble() * 0.28);
      c.drawRect(Rect.fromLTRB(x, oben, x + fenster.width * 0.16, fenster.bottom), Paint()..color = const Color(0xFF16200E));
      c.drawRect(Rect.fromLTWH(x + fenster.width * 0.04, oben + h * 0.02, h * 0.014, h * 0.02), Paint()..color = const Color(0xFFFFD27A));
    }
    c
      ..restore()
      ..drawRect(Rect.fromCenter(center: fenster.center, width: h * 0.014, height: fenster.height), Paint()..color = const Color(0xFF55391F))
      ..drawRect(Rect.fromCenter(center: fenster.center, width: fenster.width, height: h * 0.014), Paint()..color = const Color(0xFF55391F));
    // Parkett im Fischgrät, nach vorn größer.
    c
      ..save()
      ..clipRect(Rect.fromLTRB(0, boden, b, h))
      ..drawRect(Rect.fromLTRB(0, boden, b, h), Paint()..shader = ui.Gradient.linear(Offset(0, boden), Offset(0, h), const [Color(0xFF7A4F26), Color(0xFFB37B3E)]));
    final fuge = Paint()..color = const Color(0x553A2210);
    var y = boden, hoch = h * 0.045;
    for (var r = 0; y < h; r++) {
      final lang = hoch * 1.9;
      fuge.strokeWidth = hoch * 0.05;
      for (var x = -lang * 2 + (r.isOdd ? lang : 0); x < b + lang * 2; x += lang) {
        final links = ((x / lang).round() + r).isEven;
        final stab = links ? [Offset(x, y), Offset(x + lang, y + hoch), Offset(x + lang, y + hoch * 1.5), Offset(x, y + hoch * 0.5)] : [Offset(x, y + hoch), Offset(x + lang, y), Offset(x + lang, y + hoch * 0.5), Offset(x, y + hoch * 1.5)];
        c
          ..drawPath(Path()..addPolygon(stab, true), Paint()..color = (links ? const Color(0xFFFFD9A0) : const Color(0xFF5A3514)).withValues(alpha: 0.14))
          ..drawLine(stab[0], stab[1], fuge);
      }
      y += hoch;
      hoch *= 1.16;
    }
    // Licht von der Lampe auf dem Boden.
    c
      ..drawOval(Rect.fromCenter(center: Offset(b * 0.34, h * 0.78), width: b * 0.75, height: h * 0.5), Paint()..shader = ui.Gradient.radial(Offset(b * 0.34, h * 0.78), b * 0.375, const [Color(0x66FFE2A0), Color(0x00FFE2A0)]))
      ..restore();
    // Der Schreibtisch.
    final tisch = Rect.fromLTRB(b * 0.12, boden - h * 0.12, b * 0.56, boden + h * 0.14);
    c
      ..drawOval(Rect.fromCenter(center: Offset(tisch.center.dx, tisch.bottom), width: tisch.width * 1.1, height: h * 0.06), Paint()..color = const Color(0x66000000))
      ..drawRect(Rect.fromLTRB(tisch.left + b * 0.015, tisch.top + h * 0.03, tisch.right - b * 0.015, tisch.bottom), Paint()..shader = ui.Gradient.linear(tisch.topLeft, tisch.bottomLeft, const [Color(0xFF6E3F1D), Color(0xFF3B1F0C)]))
      ..drawRRect(RRect.fromRectAndRadius(Rect.fromLTRB(tisch.left, tisch.top, tisch.right, tisch.top + h * 0.035), Radius.circular(h * 0.008)), Paint()..color = const Color(0xFF9A5F2E));
    for (final (x0, x1) in const [(0.06, 0.3), (0.7, 0.94)]) {
      for (var i = 0; i < 2; i++) {
        final lade = Rect.fromLTRB(tisch.left + tisch.width * x0, tisch.top + h * (0.055 + i * 0.09), tisch.left + tisch.width * x1, tisch.top + h * (0.13 + i * 0.09));
        c
          ..drawRect(lade, Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = h * 0.007
            ..color = const Color(0xFF2B1507))
          ..drawCircle(lade.center, h * 0.011, Paint()..color = const Color(0xFFE0A94A));
      }
    }
    // Die grüne Lampe.
    final fuss = Offset(b * 0.24, tisch.top);
    c
      ..drawCircle(fuss.translate(0, -h * 0.12), h * 0.4, Paint()..shader = ui.Gradient.radial(fuss.translate(0, -h * 0.12), h * 0.4, const [Color(0x99FFE9A8), Color(0x00FFE9A8)]))
      ..drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: fuss.translate(0, -h * 0.012), width: h * 0.13, height: h * 0.024), Radius.circular(h * 0.01)), Paint()..color = const Color(0xFFD9A03E))
      ..drawRect(Rect.fromCenter(center: fuss.translate(0, -h * 0.09), width: h * 0.014, height: h * 0.16), Paint()..color = const Color(0xFFD9A03E))
      ..drawPath(Path()
        ..moveTo(fuss.dx - h * 0.13, fuss.dy - h * 0.13)
        ..quadraticBezierTo(fuss.dx - h * 0.11, fuss.dy - h * 0.22, fuss.dx, fuss.dy - h * 0.22)
        ..quadraticBezierTo(fuss.dx + h * 0.11, fuss.dy - h * 0.22, fuss.dx + h * 0.13, fuss.dy - h * 0.13)
        ..close(), Paint()..shader = ui.Gradient.linear(fuss.translate(0, -h * 0.22), fuss.translate(0, -h * 0.13), const [Color(0xFF2F8A55), Color(0xFF7FE0A0)]))
      ..drawRect(Rect.fromLTRB(fuss.dx - h * 0.12, fuss.dy - h * 0.132, fuss.dx + h * 0.12, fuss.dy - h * 0.124), Paint()..color = const Color(0xFFFFF6D8));
    // Das Telefon.
    final tel = Offset(b * 0.44, tisch.top);
    c
      ..drawPath(Path()..addPolygon([tel.translate(-h * 0.085, 0), tel.translate(-h * 0.055, -h * 0.075), tel.translate(h * 0.055, -h * 0.075), tel.translate(h * 0.085, 0)], true), Paint()..color = const Color(0xFF1B1512))
      ..drawCircle(tel.translate(0, -h * 0.036), h * 0.028, Paint()..color = const Color(0xFFE8D6A4))
      ..drawCircle(tel.translate(0, -h * 0.036), h * 0.012, Paint()..color = const Color(0xFF1B1512))
      ..drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: tel.translate(0, -h * 0.1), width: h * 0.21, height: h * 0.032), Radius.circular(h * 0.016)), Paint()..color = const Color(0xFF2B221D))
      ..drawCircle(tel.translate(-h * 0.092, -h * 0.088), h * 0.026, Paint()..color = const Color(0xFF2B221D))
      ..drawCircle(tel.translate(h * 0.092, -h * 0.088), h * 0.026, Paint()..color = const Color(0xFF2B221D));
    for (final (x, y, g) in const [(0.5, 0.86, 0.27), (0.78, 0.9, 0.62), (0.16, 0.95, 0.36)]) {
      malHuegel(c, Offset(b * x, h * y), h * g, schaut: schaut && g > 0.5);
    }
  }

  @override
  bool shouldRepaint(Parkettmaler alt) => alt.schaut != schaut;
}
