import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../stil/stil.dart';
import 'stand.dart';

/// Das Hinterzimmer in Zimmermaßen: 1600 breit, 900 hoch. Alles, was hinter den Leuten steht und hängt.
class Zimmermaler extends CustomPainter {
  const Zimmermaler(this.da, {this.name = ''});

  /// Diese Vorhaben sind geschafft, ihre Sachen stehen im Zimmer.
  final Set<Vorhaben> da;

  /// Steht auf dem Wimpel.
  final String name;

  static const breite = 1600.0, hoehe = 900.0;

  @override
  bool shouldRepaint(Zimmermaler alt) => alt.name != name || alt.da.length != da.length || !alt.da.containsAll(da);

  @override
  void paint(Canvas c, Size s) {
    c
      ..save()
      ..clipRect(Offset.zero & s)
      ..scale(s.width / breite, s.height / hoehe);
    _wand(c);
    if (da.contains(Vorhaben.anfang)) _wimpel(c);
    if (da.contains(Vorhaben.dreiSpiele)) _uhr(c);
    if (da.contains(Vorhaben.wandern)) _schiefesBild(c);
    if (da.contains(Vorhaben.zurueck)) _bumerang(c);
    if (da.contains(Vorhaben.vierHaende)) _gruppenfoto(c);
    if (da.contains(Vorhaben.dreiWochen)) _kalender(c);
    if (da.contains(Vorhaben.titel)) _schluesselbrett(c);
    _regal(c);
    _ofen(c);
    if (da.contains(Vorhaben.dreiAmTag)) _teekessel(c);
    if (da.contains(Vorhaben.fuenf)) _garderobe(c);
    da.contains(Vorhaben.fuenfzig) ? _kronleuchter(c) : _lampe(c);
    if (da.contains(Vorhaben.acht)) _lichterkette(c);
    _licht(c);
    c.restore();
  }

  static Paint _voll(Color f) => Paint()..color = f;
  static Paint _strich(Color f, double b) => Paint()
    ..color = f
    ..style = PaintingStyle.stroke
    ..strokeWidth = b
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  static Paint _lauf(Offset a, Offset b, List<Color> f, [List<double>? st]) => Paint()..shader = ui.Gradient.linear(a, b, f, st ?? [for (var i = 0; i < f.length; i++) i / (f.length - 1)]);
  static Path _weg(List<Offset> p) => Path()..addPolygon(p, true);

  static const _holz = Color(0xFF6A3B1F), _holzHell = Color(0xFF9A5E30), _holzTief = Color(0xFF3B1D0E), _messing = Color(0xFFE0B252), _papier = Color(0xFFF3E6CB);

  void _wand(Canvas c) {
    c.drawRect(const Rect.fromLTRB(0, 0, breite, 640), _lauf(Offset.zero, const Offset(0, 640), const [Color(0xFF123A40), Color(0xFF23666A), Color(0xFF1C5458)], const [0, 0.55, 1]));
    // Tapete: Rauten mit einem kleinen Blatt darin.
    final muster = _strich(const Color(0x1FF3E6CB), 2);
    for (var x = 0.0; x <= breite; x += 100) {
      for (var y = -60.0; y < 440; y += 120) {
        c
          ..drawPath(_weg([Offset(x, y), Offset(x + 50, y + 60), Offset(x, y + 120), Offset(x - 50, y + 60)]), muster)
          ..drawOval(Rect.fromCenter(center: Offset(x, y + 60), width: 12, height: 24), _voll(const Color(0x1AF3E6CB)));
      }
    }
    // Holz bis zur Hüfte.
    c
      ..drawRect(const Rect.fromLTRB(0, 440, breite, 660), _lauf(const Offset(0, 440), const Offset(0, 660), const [Color(0xFF5C3219), Color(0xFF3F200F)]))
      ..drawRect(const Rect.fromLTRB(0, 430, breite, 448), _lauf(const Offset(0, 430), const Offset(0, 448), const [_holzHell, Color(0xFF5A2F17)]));
    for (var x = 12.0; x < breite; x += 134) {
      c
        ..drawRect(Rect.fromLTRB(x, 466, x + 110, 630), _strich(const Color(0x66200D05), 5))
        ..drawRect(Rect.fromLTRB(x + 5, 471, x + 115, 635), _strich(const Color(0x33C98A55), 2));
    }
    // Dielen.
    c.drawRect(const Rect.fromLTRB(0, 660, breite, hoehe), _lauf(const Offset(0, 660), const Offset(0, hoehe), const [Color(0xFF4A2814), Color(0xFF6E4122)]));
    for (var i = 0; i < 6; i++) {
      final y = 660 + math.pow(i / 6, 1.5) * 240;
      c.drawLine(Offset(0, y.toDouble()), Offset(breite, y.toDouble()), _strich(const Color(0x55200D05), 2.5));
    }
    for (var i = -8; i <= 8; i++) {
      c.drawLine(Offset(800 + i * 104, 660), Offset(800 + i * 190, 900), _strich(const Color(0x33200D05), 2));
    }
    c.drawRect(const Rect.fromLTRB(0, 648, breite, 664), _voll(const Color(0xFF2A1208)));
  }

  void _wimpel(Canvas c) {
    const o = Offset(392, 62);
    c.drawLine(o.translate(-6, -14), o.translate(-6, 128), _strich(_holzHell, 9));
    final p = _weg([o, o.translate(250, 56), o.translate(0, 112)]);
    c
      ..drawPath(p.shift(const Offset(5, 7)), _voll(const Color(0x55000000)))
      ..drawPath(p, _lauf(o, o.translate(260, 0), const [Color(0xFFC63A28), Color(0xFF8E2018)]))
      ..drawPath(_weg([o.translate(9, 13), o.translate(198, 56), o.translate(9, 99)]), _strich(_messing, 3));
    if (name.isNotEmpty) _schrift(c, name, Rect.fromLTRB(o.dx + 16, o.dy + 28, o.dx + 148, o.dy + 84), 42, _papier);
  }

  static void _schrift(Canvas c, String text, Rect r, double groesse, Color farbe, {TextStyle? art}) {
    final t = TextPainter(
      text: TextSpan(text: text, style: (art ?? MDruckSchrift.ueberschrift).copyWith(fontSize: groesse, height: 1, color: farbe)),
      maxLines: 1,
      textDirection: TextDirection.ltr,
    )..layout();
    final m = math.min(1.0, math.min(r.width / t.width, r.height / t.height));
    c
      ..save()
      ..translate(r.center.dx, r.center.dy)
      ..scale(m)
      ..translate(-t.width / 2, -t.height / 2);
    t.paint(c, Offset.zero);
    c.restore();
    t.dispose();
  }

  void _uhr(Canvas c) {
    const m = Offset(290, 150);
    c
      ..drawCircle(m.translate(5, 8), 68, _voll(const Color(0x55000000)))
      ..drawCircle(m, 68, _lauf(m.translate(-60, -60), m.translate(60, 60), const [_holzHell, _holzTief]))
      ..drawCircle(m, 54, _voll(_papier));
    for (var i = 0; i < 12; i++) {
      final w = i * math.pi / 6, r = Offset(math.sin(w), -math.cos(w));
      c.drawLine(m + r * 47, m + r * (i % 3 == 0 ? 37 : 42), _strich(const Color(0xFF3A2416), i % 3 == 0 ? 5 : 3));
    }
    // Sie steht auf kurz nach halb neun, und sie geht vor.
    c
      ..drawLine(m, m.translate(-22, 12), _strich(const Color(0xFF3A2416), 7))
      ..drawLine(m, m.translate(11, 36), _strich(const Color(0xFF3A2416), 5))
      ..drawCircle(m, 5, _voll(const Color(0xFFC63A28)));
  }

  void _schiefesBild(Canvas c) {
    c
      ..save()
      ..translate(420, 292)
      ..rotate(0.13);
    const r = Rect.fromLTRB(-74, -52, 74, 52);
    c
      ..drawLine(const Offset(-40, -52), const Offset(-8, -84), _strich(const Color(0xFFCBB68C), 2))
      ..drawLine(const Offset(40, -52), const Offset(-8, -84), _strich(const Color(0xFFCBB68C), 2))
      ..drawRect(r.shift(const Offset(5, 8)), _voll(const Color(0x55000000)))
      ..drawRect(r, _lauf(r.topLeft, r.bottomRight, const [_messing, Color(0xFF8A5F1E)]));
    final innen = r.deflate(12);
    c
      ..drawRect(innen, _lauf(innen.topCenter, innen.bottomCenter, const [Color(0xFFF2C58C), Color(0xFFE88F62)]))
      ..save()
      ..clipRect(innen)
      ..drawCircle(const Offset(24, -8), 13, _voll(const Color(0xFFFFF0C6)))
      ..drawPath(_weg(const [Offset(-70, 44), Offset(-30, -8), Offset(4, 24), Offset(30, 2), Offset(76, 44)]), _voll(const Color(0xFF5B5E86)))
      ..drawRect(const Rect.fromLTRB(-74, 24, 74, 52), _voll(const Color(0xFF2F5B74)))
      ..drawPath(_weg(const [Offset(-32, 26), Offset(-8, 26), Offset(-13, 35), Offset(-27, 35)]), _voll(const Color(0xFF6A2A1C)))
      ..drawPath(_weg(const [Offset(-20, 2), Offset(-20, 24), Offset(-6, 24)]), _voll(_papier))
      ..restore()
      ..restore();
  }

  void _bumerang(Canvas c) {
    c
      ..save()
      ..translate(960, 256)
      ..rotate(-0.35);
    final p = Path()
      ..moveTo(-62, 30)
      ..quadraticBezierTo(-14, -52, 62, 22)
      ..quadraticBezierTo(66, 36, 52, 38)
      ..quadraticBezierTo(-6, -8, -46, 42)
      ..quadraticBezierTo(-60, 46, -62, 30)
      ..close();
    c
      ..drawPath(p.shift(const Offset(5, 7)), _voll(const Color(0x55000000)))
      ..drawPath(p, _lauf(const Offset(-60, 0), const Offset(60, 0), const [Color(0xFFD98A44), Color(0xFFA8521F)]))
      ..save()
      ..clipPath(p);
    for (final x in [-46.0, -34.0, 34.0, 46.0]) {
      c.drawLine(Offset(x, -40), Offset(x + 4, 60), _strich(_papier, 4));
    }
    c
      ..restore()
      ..restore();
  }

  void _gruppenfoto(Canvas c) {
    const r = Rect.fromLTRB(1062, 60, 1222, 176);
    c
      ..drawRect(r.shift(const Offset(5, 8)), _voll(const Color(0x55000000)))
      ..drawRect(r, _voll(const Color(0xFF241812)))
      ..drawRect(r.deflate(8), _voll(_papier))
      ..drawRect(r.deflate(17), _lauf(r.topCenter, r.bottomCenter, const [Color(0xFFB79A76), Color(0xFF7D6245)]));
    // Fünf Köpfe, alle mit geschlossenen Augen.
    for (final (i, x) in const [1090.0, 1116.0, 1143.0, 1169.0, 1195.0].indexed) {
      final m = Offset(x, i.isEven ? 116 : 106);
      c
        ..drawRRect(RRect.fromLTRBR(x - 15, m.dy + 13, x + 15, 159, const Radius.circular(7)), _voll(Color.lerp(const Color(0xFF3D2C1E), const Color(0xFF5E4630), i / 4)!))
        ..drawCircle(m, 13, _voll(const Color(0xFFE6CDA6)))
        ..drawArc(Rect.fromCircle(center: m, radius: 13), math.pi, math.pi, true, _voll(Color.lerp(const Color(0xFF2C1D12), const Color(0xFF8A6A44), (i * 2 % 5) / 4)!));
      for (final v in [-5.0, 5.0]) {
        c.drawArc(Rect.fromCircle(center: m.translate(v, 2), radius: 2.8), 0.2, 2.7, false, _strich(const Color(0xFF3A2416), 1.6));
      }
      c.drawArc(Rect.fromCircle(center: m.translate(0, 6), radius: 4), 0.3, 2.5, false, _strich(const Color(0xFF7A3B2A), 1.6));
    }
  }

  void _kalender(Canvas c) {
    const r = Rect.fromLTRB(1262, 74, 1364, 208);
    c
      ..drawRect(r.shift(const Offset(5, 7)), _voll(const Color(0x55000000)))
      ..drawRect(r, _voll(const Color(0xFFFBF3DF)))
      ..drawRect(const Rect.fromLTRB(1262, 74, 1364, 102), _voll(const Color(0xFFC63A28)))
      ..drawCircle(const Offset(1313, 72), 6, _voll(const Color(0xFF3A2416)));
    for (var i = 0; i < 20; i++) {
      final x = 1273 + (i % 4) * 22.0, y = 112 + (i ~/ 4) * 18.0, f = Rect.fromLTWH(x, y, 15, 12);
      c.drawRect(f, _strich(const Color(0x66503A24), 1.4));
      if (i < 17) {
        c
          ..drawLine(f.topLeft, f.bottomRight, _strich(const Color(0xFFC63A28), 2.4))
          ..drawLine(f.topRight, f.bottomLeft, _strich(const Color(0xFFC63A28), 2.4));
      }
    }
  }

  void _schluesselbrett(Canvas c) {
    const r = Rect.fromLTRB(1040, 214, 1250, 246);
    c
      ..drawRRect(RRect.fromRectAndRadius(r.shift(const Offset(4, 6)), const Radius.circular(6)), _voll(const Color(0x55000000)))
      ..drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(6)), _lauf(r.topCenter, r.bottomCenter, const [_holzHell, _holz]));
    for (var i = 0; i < 8; i++) {
      final x = 1058.0 + i * 25;
      c
        ..drawRect(Rect.fromLTWH(x - 9, 220, 18, 9), _voll(_messing))
        ..drawCircle(Offset(x, 238), 2.6, _voll(const Color(0xFF2A1208)))
        ..drawCircle(Offset(x, 246), 5, _strich(i.isEven ? _messing : const Color(0xFFB9BEC6), 2.6))
        ..drawLine(Offset(x, 251), Offset(x, 266 + (i * 5 % 7)), _strich(i.isEven ? _messing : const Color(0xFFB9BEC6), 2.8))
        ..drawLine(Offset(x, 264), Offset(x + 5, 264), _strich(i.isEven ? _messing : const Color(0xFFB9BEC6), 2.4));
    }
  }

  void _regal(Canvas c) {
    const r = Rect.fromLTRB(22, 96, 212, 664);
    c
      ..drawRect(r.shift(const Offset(8, 6)), _voll(const Color(0x44000000)))
      ..drawRect(r, _lauf(r.topLeft, r.topRight, const [_holzTief, Color(0xFF4C2813), _holzTief]))
      ..drawRect(const Rect.fromLTRB(34, 108, 200, 656), _voll(const Color(0xFF241007)));
    for (final y in [214.0, 326.0, 438.0, 550.0, 656.0]) {
      c.drawRect(Rect.fromLTRB(30, y, 204, y + 10), _lauf(Offset(0, y), Offset(0, y + 10), const [_holzHell, _holz]));
    }
    // Alte Protokollbücher füllen, was noch frei ist.
    void buecher(double x0, double x1, double y, int saat) {
      final w = math.Random(saat);
      const farben = [Color(0xFF7A2E22), Color(0xFF2F5B4A), Color(0xFF32466B), Color(0xFF8A6428), Color(0xFF55324A)];
      var x = x0;
      while (x < x1 - 9) {
        final b = math.min(9.0 + w.nextDouble() * 9, x1 - x), h = 56.0 + w.nextDouble() * 26;
        final f = farben[w.nextInt(5)];
        c
          ..drawRect(Rect.fromLTRB(x, y - h, x + b - 1, y), _lauf(Offset(x, 0), Offset(x + b, 0), [Color.lerp(f, Colors.white, 0.12)!, Color.lerp(f, Colors.black, 0.3)!]))
          ..drawRect(Rect.fromLTRB(x, y - h + 9, x + b - 1, y - h + 13), _voll(const Color(0xAAE0B252)));
        x += b;
      }
    }

    da.contains(Vorhaben.spaet) ? _eule(c, const Offset(82, 214)) : buecher(40, 118, 214, 3);
    buecher(122, 196, 214, 5);
    if (da.contains(Vorhaben.sechsSpiele)) {
      _radio(c, const Rect.fromLTRB(46, 250, 190, 326));
    } else {
      buecher(40, 168, 326, 8);
    }
    if (da.contains(Vorhaben.eigene)) {
      _telefon(c, const Offset(118, 438));
    } else {
      buecher(66, 196, 438, 13);
    }
    if (da.contains(Vorhaben.gemeinsam)) {
      _globus(c, const Offset(86, 550));
      buecher(146, 196, 550, 21);
    } else {
      buecher(40, 150, 550, 21);
    }
    if (da.contains(Vorhaben.fremd)) {
      _spiele(c);
    } else {
      buecher(44, 128, 656, 34);
    }
  }

  void _eule(Canvas c, Offset u) {
    final k = Path()
      ..moveTo(u.dx - 28, u.dy)
      ..cubicTo(u.dx - 40, u.dy - 40, u.dx - 34, u.dy - 72, u.dx - 27, u.dy - 90)
      ..lineTo(u.dx - 12, u.dy - 78)
      ..lineTo(u.dx + 12, u.dy - 78)
      ..lineTo(u.dx + 27, u.dy - 90)
      ..cubicTo(u.dx + 34, u.dy - 72, u.dx + 40, u.dy - 40, u.dx + 28, u.dy)
      ..close();
    c
      ..drawPath(k, _lauf(u.translate(-34, 0), u.translate(34, 0), const [Color(0xFFB67A42), Color(0xFF6A3B1F)]))
      ..drawOval(Rect.fromCenter(center: u.translate(0, -26), width: 38, height: 44), _voll(const Color(0xFFD8A66B)));
    for (final v in [-13.0, 13.0]) {
      c
        ..drawCircle(u.translate(v, -60), 12.5, _voll(_papier))
        ..drawCircle(u.translate(v, -60), 6, _voll(const Color(0xFF26160C)))
        ..drawCircle(u.translate(v - 2, -62.5), 2, _voll(Colors.white));
    }
    c.drawPath(_weg([u.translate(-5, -53), u.translate(5, -53), u.translate(0, -42)]), _voll(_messing));
    for (final y in [-34.0, -24.0, -14.0]) {
      c.drawArc(Rect.fromCenter(center: u.translate(0, y), width: 22, height: 10), 0.2, 2.7, false, _strich(const Color(0x886A3B1F), 2));
    }
  }

  void _radio(Canvas c, Rect r) {
    c
      ..drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(16)), _lauf(r.topCenter, r.bottomCenter, const [Color(0xFFB0683A), Color(0xFF713A1B)]))
      ..drawRRect(RRect.fromLTRBR(r.left + 10, r.top + 10, r.left + 78, r.bottom - 10, const Radius.circular(8)), _voll(const Color(0xFFD9B98A)));
    for (var y = r.top + 17; y < r.bottom - 12; y += 7) {
      c.drawLine(Offset(r.left + 15, y), Offset(r.left + 73, y), _strich(const Color(0x885A3416), 2));
    }
    final skala = Rect.fromLTRB(r.left + 88, r.top + 12, r.right - 10, r.top + 34);
    c
      ..drawRect(skala, _voll(const Color(0xFFFFD98A)))
      ..drawLine(skala.topCenter.translate(6, 2), skala.bottomCenter.translate(6, -2), _strich(const Color(0xFFC63A28), 2.6))
      ..drawCircle(Offset(r.left + 98, r.bottom - 21), 9, _voll(_papier))
      ..drawCircle(Offset(r.right - 20, r.bottom - 21), 9, _voll(_papier));
  }

  void _telefon(Canvas c, Offset u) {
    const s = Color(0xFF17181C);
    c
      ..drawPath(
        Path()
          ..moveTo(u.dx - 46, u.dy)
          ..cubicTo(u.dx - 40, u.dy - 34, u.dx - 24, u.dy - 46, u.dx, u.dy - 46)
          ..cubicTo(u.dx + 24, u.dy - 46, u.dx + 40, u.dy - 34, u.dx + 46, u.dy)
          ..close(),
        _lauf(u.translate(-40, -46), u.translate(40, 0), const [Color(0xFF4A4D57), s]),
      )
      ..drawCircle(u.translate(0, -20), 17, _voll(_papier))
      ..drawCircle(u.translate(0, -20), 6, _voll(s));
    for (var i = 0; i < 9; i++) {
      final w = -2.4 + i * 0.6;
      c.drawCircle(u.translate(math.cos(w) * 11.5, -20 + math.sin(w) * 11.5), 2.2, _voll(s));
    }
    c.drawPath(
      Path()
        ..moveTo(u.dx - 52, u.dy - 48)
        ..quadraticBezierTo(u.dx, u.dy - 78, u.dx + 52, u.dy - 48),
      _strich(s, 15),
    );
    for (final v in [-48.0, 48.0]) {
      c.drawOval(Rect.fromCenter(center: u.translate(v, -46), width: 26, height: 20), _voll(const Color(0xFF2B2D34)));
    }
  }

  void _globus(Canvas c, Offset u) {
    final m = u.translate(0, -52);
    c
      ..drawRRect(RRect.fromLTRBR(u.dx - 24, u.dy - 8, u.dx + 24, u.dy, const Radius.circular(3)), _voll(_holzHell))
      ..drawLine(u.translate(0, -8), u.translate(0, -18), _strich(_messing, 6))
      ..drawArc(Rect.fromCircle(center: m, radius: 42), -0.9, 3.4, false, _strich(_messing, 4))
      ..drawCircle(m, 35, Paint()..shader = ui.Gradient.radial(m.translate(-12, -14), 52, const [Color(0xFF7CC0D2), Color(0xFF23566E)]))
      ..save()
      ..clipPath(Path()..addOval(Rect.fromCircle(center: m, radius: 35)))
      ..drawPath(
        Path()
          ..moveTo(m.dx - 26, m.dy - 24)
          ..cubicTo(m.dx - 6, m.dy - 34, m.dx + 4, m.dy - 18, m.dx - 6, m.dy - 6)
          ..cubicTo(m.dx - 14, m.dy + 2, m.dx - 4, m.dy + 14, m.dx - 14, m.dy + 24)
          ..cubicTo(m.dx - 26, m.dy + 10, m.dx - 30, m.dy - 6, m.dx - 26, m.dy - 24),
        _voll(const Color(0xFF8FA85A)),
      )
      ..drawOval(Rect.fromCenter(center: m.translate(22, -12), width: 24, height: 30), _voll(const Color(0xFF8FA85A)))
      ..drawCircle(m.translate(9, 15), 7, _voll(const Color(0x66102A38)))
      ..restore();
  }

  void _spiele(Canvas c) {
    for (final (i, f) in const [Color(0xFFB83A2C), Color(0xFF2F6F8E), Color(0xFFE0A93C), Color(0xFF4F7D4A)].indexed) {
      final y = 656.0 - (i + 1) * 21, x = 46 + (i * 7 % 12).toDouble();
      c
        ..drawRect(Rect.fromLTRB(x, y, x + 138 - i * 9, y + 20), _lauf(Offset(0, y), Offset(0, y + 20), [Color.lerp(f, Colors.white, 0.18)!, Color.lerp(f, Colors.black, 0.25)!]))
        ..drawRect(Rect.fromLTRB(x + 26, y + 5, x + 86, y + 15), _voll(const Color(0xDDFBF3DF)));
    }
  }

  void _ofen(Canvas c) {
    const kachel = Color(0xFF3F8A78), tief = Color(0xFF1E4C42);
    const r = Rect.fromLTRB(1424, 214, 1582, 690);
    c
      ..drawRect(r.shift(const Offset(-9, 5)), _voll(const Color(0x44000000)))
      ..drawRect(const Rect.fromLTRB(1470, 0, 1510, 220), _lauf(const Offset(1470, 0), const Offset(1510, 0), const [Color(0xFF23282B), Color(0xFF5A6468), Color(0xFF1B1F22)], const [0, 0.35, 1]))
      ..drawRect(r, _lauf(r.topLeft, r.topRight, const [Color(0xFF63B29C), kachel, tief], const [0, 0.4, 1]));
    for (var y = 226.0; y < 470; y += 58) {
      for (var i = 0; i < 3; i++) {
        final k = Rect.fromLTWH(1430.0 + i * 50, y, 46, 54);
        c
          ..drawRect(k, _strich(const Color(0x55103028), 3))
          ..drawCircle(k.center, 12, _strich(const Color(0x55D8F2E2), 3))
          ..drawCircle(k.center, 4, _voll(const Color(0x55D8F2E2)));
      }
    }
    c
      ..drawRect(const Rect.fromLTRB(1412, 200, 1594, 222), _lauf(const Offset(0, 200), const Offset(0, 222), const [Color(0xFF82C9B4), tief]))
      ..drawRect(const Rect.fromLTRB(1412, 462, 1594, 482), _lauf(const Offset(0, 462), const Offset(0, 482), const [Color(0xFF82C9B4), tief]))
      ..drawRect(const Rect.fromLTRB(1412, 668, 1594, 692), _voll(const Color(0xFF17362F)));
    final tuer = RRect.fromLTRBAndCorners(1454, 506, 1552, 636, topLeft: const Radius.circular(49), topRight: const Radius.circular(49));
    c
      ..drawRRect(tuer.inflate(8), _voll(const Color(0xFF14181A)))
      ..drawRRect(tuer, Paint()..shader = ui.Gradient.radial(const Offset(1503, 626), 112, const [Color(0xFFFFF0B0), Color(0xFFFF9A35), Color(0xFFB5341B)], const [0, 0.45, 1]));
    for (final x in [1470.0, 1487.0, 1503.0, 1519.0, 1536.0]) {
      c.drawLine(Offset(x, 508), Offset(x, 636), _strich(const Color(0xFF14181A), 5));
    }
    c.drawRect(const Rect.fromLTRB(1200, 420, breite, hoehe), Paint()..shader = ui.Gradient.radial(const Offset(1503, 610), 330, const [Color(0x55FFA040), Color(0x00FFA040)]));
  }

  void _teekessel(Canvas c) {
    const u = Offset(1546, 200);
    c
      ..drawArc(Rect.fromCenter(center: u.translate(0, -50), width: 52, height: 48), math.pi, math.pi, false, _strich(const Color(0xFF241812), 6))
      ..drawPath(
        Path()
          ..moveTo(u.dx - 26, u.dy - 16)
          ..quadraticBezierTo(u.dx - 50, u.dy - 22, u.dx - 50, u.dy - 46),
        _strich(const Color(0xFFB4492C), 10),
      )
      ..drawPath(
        Path()
          ..moveTo(u.dx - 36, u.dy)
          ..cubicTo(u.dx - 42, u.dy - 34, u.dx - 24, u.dy - 48, u.dx, u.dy - 48)
          ..cubicTo(u.dx + 24, u.dy - 48, u.dx + 42, u.dy - 34, u.dx + 36, u.dy)
          ..close(),
        _lauf(u.translate(-36, 0), u.translate(36, 0), const [Color(0xFFF08A5A), Color(0xFFC4502F), Color(0xFF7C2A17)], const [0, 0.45, 1]),
      )
      ..drawCircle(u.translate(0, -51), 5, _voll(_messing));
    for (final (i, x) in [-58.0, -66.0, -60.0].indexed) {
      c.drawCircle(u.translate(x, -66.0 - i * 22), 9.0 + i * 4, _voll(Colors.white.withValues(alpha: 0.26 - i * 0.07)));
    }
  }

  void _garderobe(Canvas c) {
    const x = 262.0;
    c
      ..drawLine(const Offset(x, 268), const Offset(x, 700), _strich(_holzTief, 13))
      ..drawLine(const Offset(x - 2, 268), const Offset(x - 2, 700), _strich(_holzHell, 5));
    for (final v in [-1.0, 1.0]) {
      c
        ..drawPath(
          Path()
            ..moveTo(x, 300)
            ..quadraticBezierTo(x + v * 34, 306, x + v * 40, 276),
          _strich(_holzHell, 8),
        )
        ..drawLine(const Offset(x, 690), Offset(x + v * 34, 712), _strich(_holzTief, 11));
    }
    void mantel(double m, double oben, Color f, double b) {
      final p = Path()
        ..moveTo(m - 10, oben)
        ..lineTo(m + 10, oben)
        ..quadraticBezierTo(m + b, oben + 26, m + b + 3, oben + 220)
        ..lineTo(m - b - 3, oben + 220)
        ..quadraticBezierTo(m - b, oben + 26, m - 10, oben)
        ..close();
      c
        ..drawPath(p, _lauf(Offset(m - b, 0), Offset(m + b, 0), [Color.lerp(f, Colors.white, 0.14)!, f, Color.lerp(f, Colors.black, 0.35)!], const [0, 0.45, 1]))
        ..drawLine(Offset(m, oben + 26), Offset(m, oben + 216), _strich(const Color(0x44000000), 2.5));
      for (final y in [70.0, 106.0, 142.0]) {
        c.drawCircle(Offset(m + 6, oben + y), 3, _voll(const Color(0x99000000)));
      }
    }

    mantel(x - 32, 302, const Color(0xFF8A4A2B), 27);
    mantel(x + 32, 306, const Color(0xFF3F5470), 27);
    // Ein Schal, und ganz oben ein Hut.
    c
      ..drawLine(const Offset(x + 14, 312), const Offset(x + 8, 452), _strich(const Color(0xFFC63A28), 11))
      ..drawOval(const Rect.fromLTRB(x - 36, 252, x + 36, 272), _voll(const Color(0xFF241A16)))
      ..drawRRect(RRect.fromLTRBAndCorners(x - 21, 222, x + 21, 264, topLeft: const Radius.circular(15), topRight: const Radius.circular(15)), _voll(const Color(0xFF332722)))
      ..drawRect(const Rect.fromLTRB(x - 21, 250, x + 21, 259), _voll(const Color(0xFFB08A3E)));
  }

  void _lampe(Canvas c) {
    c.drawLine(const Offset(800, 0), const Offset(800, 74), _strich(const Color(0xFF17110D), 5));
    final schirm = Path()
      ..moveTo(764, 74)
      ..lineTo(836, 74)
      ..quadraticBezierTo(886, 104, 904, 142)
      ..lineTo(696, 142)
      ..quadraticBezierTo(714, 104, 764, 74)
      ..close();
    c
      ..drawPath(schirm, _lauf(const Offset(696, 0), const Offset(904, 0), const [Color(0xFF2F7D5C), Color(0xFF7CCB9F), Color(0xFF1C5139)], const [0, 0.35, 1]))
      ..drawOval(const Rect.fromLTRB(696, 132, 904, 152), _voll(const Color(0xFFFFF3C4)))
      ..drawRRect(RRect.fromLTRBR(786, 58, 814, 76, const Radius.circular(5)), _voll(_messing));
  }

  void _kronleuchter(Canvas c) {
    c.drawLine(const Offset(800, 0), const Offset(800, 46), _strich(_messing, 5));
    for (final (b, y) in [(146.0, 112.0), (82.0, 74.0)]) {
      c.drawPath(
        Path()
          ..moveTo(800 - b, y)
          ..cubicTo(800 - b * 0.6, y + 58, 800 + b * 0.6, y + 58, 800 + b, y),
        _strich(_messing, 7),
      );
      final n = b > 100 ? 7 : 5;
      for (var i = 0; i < n; i++) {
        final t = i / (n - 1), x = 800 - b + 2 * b * t, tief = y + 43.5 * 4 * t * (1 - t);
        c
          ..drawRect(Rect.fromLTRB(x - 5, tief - 34, x + 5, tief - 4), _voll(const Color(0xFFFFF6DC)))
          ..drawOval(Rect.fromCenter(center: Offset(x, tief - 43), width: 9, height: 19), _voll(const Color(0xFFFFD25A)))
          ..drawCircle(Offset(x, tief - 42), 22, _voll(const Color(0x33FFE7A0)))
          ..drawOval(Rect.fromCenter(center: Offset(x, tief - 3), width: 24, height: 8), _voll(const Color(0xFFB98A33)))
          ..drawPath(_weg([Offset(x, tief + 6), Offset(x + 5, tief + 17), Offset(x, tief + 28), Offset(x - 5, tief + 17)]), _voll(const Color(0xCCDDF3F7)));
      }
    }
    c
      ..drawOval(const Rect.fromLTRB(782, 36, 818, 162), _lauf(const Offset(782, 0), const Offset(818, 0), const [Color(0xFFB98A33), Color(0xFFFFE9A8), Color(0xFF8D6120)]))
      ..drawPath(_weg(const [Offset(800, 160), Offset(811, 180), Offset(800, 206), Offset(789, 180)]), _voll(const Color(0xEEDDF3F7)));
  }

  void _lichterkette(Canvas c) {
    const farben = [Color(0xFFFFD25A), Color(0xFFFF7A4D), Color(0xFF7CD0B0), Color(0xFFF7E6B8)];
    for (var feld = 0; feld < 4; feld++) {
      final x0 = feld * 400.0;
      c.drawPath(
        Path()
          ..moveTo(x0, 14)
          ..quadraticBezierTo(x0 + 200, 78, x0 + 400, 14),
        _strich(const Color(0xFF14201F), 3),
      );
      for (var i = 0; i < 7; i++) {
        final t = (i + 0.5) / 7, m = Offset(x0 + 400 * t, 14 + 128 * t * (1 - t) + 11), f = farben[(feld * 7 + i) % 4];
        c
          ..drawCircle(m, 21, _voll(f.withValues(alpha: 0.2)))
          ..drawOval(Rect.fromCenter(center: m, width: 13, height: 18), _voll(f));
      }
    }
  }

  /// Der Lichtkegel über dem Tisch, die Ecken liegen im Dunkeln.
  void _licht(Canvas c) {
    c
      ..drawRect(const Rect.fromLTRB(0, 0, breite, hoehe), Paint()..shader = ui.Gradient.radial(const Offset(800, 240), 620, const [Color(0x50FFE3A0), Color(0x18FFE3A0), Color(0x00FFE3A0)], const [0, 0.5, 1]))
      ..drawRect(const Rect.fromLTRB(0, 0, breite, hoehe), Paint()..shader = ui.Gradient.radial(const Offset(800, 430), 1020, const [Color(0x00000000), Color(0x00000000), Color(0x88050F12)], const [0, 0.6, 1]));
  }
}

/// Die Polsterbank zwischen den beiden Reihen, wenn es voll wird: Dahinter steht, wer in der zweiten sitzt.
class Bankmaler extends CustomPainter {
  const Bankmaler();

  @override
  bool shouldRepaint(Bankmaler alt) => false;

  @override
  void paint(Canvas c, Size s) {
    c
      ..save()
      ..scale(s.width / Zimmermaler.breite, s.height / Zimmermaler.hoehe);
    const l = 286.0, r = 1314.0, o = 532.0, u = 690.0;
    final polster = RRect.fromLTRBAndCorners(l + 10, o + 12, r - 10, u, topLeft: const Radius.circular(20), topRight: const Radius.circular(20));
    c
      ..drawRRect(polster.shift(const Offset(0, -5)).inflate(6), Zimmermaler._voll(const Color(0x40000000)))
      ..drawRRect(polster, Zimmermaler._lauf(const Offset(0, o), const Offset(0, u), const [Color(0xFF9C4038), Color(0xFF6B2320), Color(0xFF451412)]))
      ..save()
      ..clipRRect(polster);
    // Abgenäht in Rauten, mit einem Knopf in jeder Ecke.
    for (var x = l - 40; x < r + 40; x += 64) {
      c
        ..drawLine(Offset(x, o + 12), Offset(x + 150, u), Zimmermaler._strich(const Color(0x33200505), 3))
        ..drawLine(Offset(x + 150, o + 12), Offset(x, u), Zimmermaler._strich(const Color(0x33200505), 3));
    }
    c.restore();
    final leiste = RRect.fromLTRBR(l, o, r, o + 20, const Radius.circular(10));
    c
      ..drawRRect(leiste, Zimmermaler._lauf(const Offset(0, o), const Offset(0, o + 20), const [Color(0xFFC98A4C), Color(0xFF6A3B1F)]))
      ..drawLine(const Offset(l + 12, o + 5), const Offset(r - 12, o + 5), Zimmermaler._strich(const Color(0x66FFE2B0), 2))
      ..restore();
  }
}

/// Was vor den Leuten steht: der Tisch und alles darauf, dazu Sessel, Gummibaum und Fußmatte.
class Tischmaler extends CustomPainter {
  const Tischmaler(this.da);
  final Set<Vorhaben> da;

  @override
  bool shouldRepaint(Tischmaler alt) => alt.da.length != da.length || !alt.da.containsAll(da);

  /// Vorderkante und Fläche des Tisches.
  static const platte = Rect.fromLTRB(300, 636, 1300, 706);

  static Paint _voll(Color f) => Zimmermaler._voll(f);
  static Paint _strich(Color f, double b) => Zimmermaler._strich(f, b);

  @override
  void paint(Canvas c, Size s) {
    c
      ..save()
      ..scale(s.width / Zimmermaler.breite, s.height / Zimmermaler.hoehe);
    _pult(c);
    _tisch(c);
    if (da.contains(Vorhaben.sonntag)) _kuchen(c, const Offset(370, 686));
    if (da.contains(Vorhaben.reden)) _megafon(c, const Offset(1066, 690));
    _buch(c, const Offset(640, 694));
    if (da.contains(Vorhaben.katze)) _katze(c, const Offset(1206, 690));
    if (da.contains(Vorhaben.neu)) _fussmatte(c);
    if (da.contains(Vorhaben.zehn)) _gummibaum(c);
    if (da.contains(Vorhaben.verteidigt)) _sessel(c);
    c.restore();
  }

  /// Das Stehpult des Schriftführers. Sitzt er am Tisch, liegt dort nur noch ein Zettel.
  void _pult(Canvas c) {
    c
      ..drawPath(Zimmermaler._weg(const [Offset(1322, 566), Offset(1412, 566), Offset(1404, 842), Offset(1330, 842)]), Zimmermaler._lauf(const Offset(1322, 0), const Offset(1412, 0), const [Color(0xFF9A5E30), Color(0xFF4A2712)]))
      ..drawRect(const Rect.fromLTRB(1338, 604, 1396, 700), _strich(const Color(0x66200D05), 4))
      ..drawPath(Zimmermaler._weg(const [Offset(1306, 540), Offset(1428, 540), Offset(1420, 572), Offset(1314, 572)]), Zimmermaler._lauf(const Offset(0, 540), const Offset(0, 572), const [Color(0xFFB4743C), Color(0xFF6A3B1F)]))
      ..drawPath(Zimmermaler._weg(const [Offset(1330, 532), Offset(1392, 530), Offset(1398, 548), Offset(1326, 550)]), _voll(const Color(0xFFFBF3DF)));
    for (final y in [536.0, 541.0]) {
      c.drawLine(Offset(1338, y), Offset(1384, y), _strich(const Color(0x88503A24), 1.6));
    }
  }

  void _tisch(Canvas c) {
    c.drawOval(const Rect.fromLTRB(300, 838, 1300, 896), _voll(const Color(0x66120703)));
    for (final x in [372.0, 1228.0]) {
      c
        ..drawPath(
          Path()
            ..moveTo(x - 22, 716)
            ..cubicTo(x - 34, 780, x - 6, 800, x - 16, 866)
            ..lineTo(x + 16, 866)
            ..cubicTo(x + 6, 800, x + 34, 780, x + 22, 716)
            ..close(),
          Zimmermaler._lauf(Offset(x - 30, 0), Offset(x + 30, 0), const [Color(0xFF8E5528), Color(0xFF3B1D0E)]),
        )
        ..drawOval(Rect.fromCenter(center: Offset(x, 868), width: 56, height: 20), _voll(const Color(0xFF2E150A)));
    }
    // Filzdecke, die vorn überhängt.
    final decke = Path()..moveTo(platte.left, 676);
    decke.lineTo(platte.left - 14, 756);
    for (var i = 0; i < 20; i++) {
      final x = platte.left - 14 + (i + 1) * (platte.width + 28) / 20;
      decke.quadraticBezierTo(x - 25.7, 756 + (i.isEven ? 18 : 10), x, 756);
    }
    decke
      ..lineTo(platte.right, 676)
      ..close();
    c
      ..drawPath(decke, Zimmermaler._lauf(const Offset(0, 676), const Offset(0, 770), const [Color(0xFF9E2F22), Color(0xFF5E150F)]))
      ..drawPath(
        Path()
          ..moveTo(platte.left + 30, platte.top)
          ..lineTo(platte.right - 30, platte.top)
          ..quadraticBezierTo(platte.right + 6, platte.top + 8, platte.right, 684)
          ..quadraticBezierTo(platte.right, platte.bottom, platte.right - 40, platte.bottom)
          ..lineTo(platte.left + 40, platte.bottom)
          ..quadraticBezierTo(platte.left, platte.bottom, platte.left, 684)
          ..quadraticBezierTo(platte.left - 6, platte.top + 8, platte.left + 30, platte.top)
          ..close(),
        Paint()..shader = ui.Gradient.radial(const Offset(800, 650), 620, const [Color(0xFFD5533A), Color(0xFFA32F20)]),
      )
      ..drawLine(const Offset(340, 706), const Offset(1260, 706), _strich(const Color(0xFFE0B252), 4));
    for (var i = 1; i < 20; i++) {
      final x = platte.left - 14 + i * (platte.width + 28) / 20;
      c.drawLine(Offset(x, 716), Offset(x + (i - 10) * 0.5, 755), _strich(const Color(0x33000000), 3));
    }
  }

  void _buch(Canvas c, Offset u) {
    for (final v in [-1.0, 1.0]) {
      final seite = Path()
        ..moveTo(u.dx, u.dy - 22)
        ..quadraticBezierTo(u.dx + v * 34, u.dy - 36, u.dx + v * 72, u.dy - 24)
        ..lineTo(u.dx + v * 84, u.dy)
        ..quadraticBezierTo(u.dx + v * 40, u.dy - 10, u.dx, u.dy + 4)
        ..close();
      c
        ..drawPath(seite.shift(const Offset(0, 7)), _voll(const Color(0xFF3B1D0E)))
        ..drawPath(seite, Zimmermaler._lauf(Offset(u.dx, 0), Offset(u.dx + v * 80, 0), const [Color(0xFFDCC9A2), Color(0xFFFFF7E4)]));
      for (var i = 0; i < 3; i++) {
        c.drawLine(u.translate(v * (12 + i * 3), -18.0 + i * 6), u.translate(v * (62 + i * 4), -22.0 + i * 6.5), _strich(const Color(0x77503A24), 2));
      }
    }
    c
      ..drawLine(u.translate(66, -14), u.translate(112, -50), _strich(const Color(0xFFE9EDF2), 6))
      ..drawLine(u.translate(60, -9), u.translate(70, -17), _strich(const Color(0xFF241812), 4));
  }

  void _kuchen(Canvas c, Offset u) {
    c
      ..drawOval(Rect.fromCenter(center: u.translate(0, -4), width: 150, height: 30), _voll(const Color(0xFFF6EFE0)))
      ..drawOval(Rect.fromCenter(center: u.translate(0, -8), width: 126, height: 22), _voll(const Color(0xFFD9CDB4)))
      ..drawRRect(RRect.fromLTRBR(u.dx - 48, u.dy - 46, u.dx + 48, u.dy - 8, const Radius.circular(8)), Zimmermaler._lauf(u.translate(0, -46), u.translate(0, -8), const [Color(0xFF8A4A22), Color(0xFF5C2C12)]))
      ..drawRRect(RRect.fromLTRBR(u.dx - 50, u.dy - 52, u.dx + 50, u.dy - 34, const Radius.circular(8)), _voll(const Color(0xFFFFE9C9)));
    for (final x in [-34.0, -12.0, 12.0, 34.0]) {
      c
        ..drawCircle(u.translate(x, -55), 7, _voll(const Color(0xFFC63A28)))
        ..drawCircle(u.translate(x - 2, -57), 2, _voll(const Color(0xAAFFFFFF)));
    }
    final glocke = Path()
      ..moveTo(u.dx - 64, u.dy - 8)
      ..lineTo(u.dx - 64, u.dy - 46)
      ..cubicTo(u.dx - 60, u.dy - 100, u.dx + 60, u.dy - 100, u.dx + 64, u.dy - 46)
      ..lineTo(u.dx + 64, u.dy - 8);
    c
      ..drawPath(glocke, _voll(const Color(0x2EDDF3F7)))
      ..drawPath(glocke, _strich(const Color(0x99E8F8FA), 3))
      ..drawCircle(u.translate(0, -94), 8, _voll(const Color(0xDDE8F8FA)))
      ..drawLine(u.translate(-50, -20), u.translate(-48, -54), _strich(const Color(0x99FFFFFF), 5));
  }

  void _megafon(Canvas c, Offset u) {
    c
      ..save()
      ..translate(u.dx, u.dy - 34)
      ..rotate(-0.2)
      ..drawLine(const Offset(-16, 8), const Offset(-10, 34), _strich(const Color(0xFF241812), 9))
      ..drawPath(Zimmermaler._weg(const [Offset(-44, -9), Offset(38, -32), Offset(38, 32), Offset(-44, 9)]), Zimmermaler._lauf(const Offset(0, -32), const Offset(0, 32), const [Color(0xFFFFE08A), Color(0xFFD9982A), Color(0xFF8A5716)], const [0, 0.45, 1]))
      ..drawOval(const Rect.fromLTRB(28, -34, 50, 34), _voll(const Color(0xFF5E3A10)))
      ..drawOval(const Rect.fromLTRB(32, -28, 47, 28), _voll(const Color(0xFF2B1905)))
      ..drawRRect(RRect.fromLTRBR(-54, -12, -42, 12, const Radius.circular(4)), _voll(const Color(0xFFC63A28)))
      ..restore();
  }

  void _katze(Canvas c, Offset u) {
    const fell = Color(0xFF23242B), hell = Color(0xFF3B3D48);
    c
      ..drawOval(Rect.fromCenter(center: u.translate(4, 0), width: 130, height: 18), _voll(const Color(0x55000000)))
      ..drawPath(
        Path()
          ..moveTo(u.dx + 44, u.dy - 8)
          ..cubicTo(u.dx + 92, u.dy - 4, u.dx + 86, u.dy + 44, u.dx + 62, u.dy + 40),
        _strich(fell, 13),
      )
      ..drawPath(
        Path()
          ..moveTo(u.dx - 36, u.dy)
          ..cubicTo(u.dx - 40, u.dy - 60, u.dx - 6, u.dy - 78, u.dx + 18, u.dy - 60)
          ..cubicTo(u.dx + 50, u.dy - 44, u.dx + 58, u.dy - 12, u.dx + 50, u.dy)
          ..close(),
        Zimmermaler._lauf(u.translate(-40, -60), u.translate(50, 0), const [hell, fell]),
      )
      ..drawPath(Zimmermaler._weg([u.translate(-44, -92), u.translate(-46, -128), u.translate(-20, -108)]), _voll(fell))
      ..drawPath(Zimmermaler._weg([u.translate(8, -94), u.translate(12, -128), u.translate(-12, -108)]), _voll(fell))
      ..drawOval(Rect.fromCenter(center: u.translate(-17, -86), width: 66, height: 56), _voll(fell));
    for (final v in [-14.0, 14.0]) {
      c
        ..drawOval(Rect.fromCenter(center: u.translate(-17 + v, -88), width: 15, height: 17), _voll(const Color(0xFFF2C14E)))
        ..drawOval(Rect.fromCenter(center: u.translate(-17 + v, -88), width: 5, height: 14), _voll(const Color(0xFF14100C)))
        ..drawLine(u.translate(-17 + v * 0.7, -74), u.translate(-17 + v * 2.9, -79), _strich(const Color(0x99FFFFFF), 1.6))
        ..drawLine(u.translate(-17 + v * 0.7, -72), u.translate(-17 + v * 2.9, -70), _strich(const Color(0x99FFFFFF), 1.6))
        ..drawOval(Rect.fromCenter(center: u.translate(-14 + v, -3), width: 22, height: 13), _voll(hell));
    }
    c.drawPath(Zimmermaler._weg([u.translate(-21, -79), u.translate(-13, -79), u.translate(-17, -74)]), _voll(const Color(0xFFE58A86)));
  }

  void _fussmatte(Canvas c) {
    c
      ..drawPath(Zimmermaler._weg(const [Offset(420, 846), Offset(640, 846), Offset(664, 894), Offset(396, 894)]), _voll(const Color(0xFF8E6A36)))
      ..drawPath(Zimmermaler._weg(const [Offset(430, 852), Offset(630, 852), Offset(650, 888), Offset(410, 888)]), _strich(const Color(0xFF4A3114), 4));
    // Ein Pfeil nach drinnen versteht jeder, in jeder Sprache.
    c.drawPath(Zimmermaler._weg(const [Offset(530, 856), Offset(560, 871), Offset(541, 871), Offset(543, 884), Offset(517, 884), Offset(519, 871), Offset(500, 871)]), _voll(const Color(0xFF4A3114)));
  }

  void _gummibaum(Canvas c) {
    const u = Offset(126, 872);
    c
      ..drawOval(Rect.fromCenter(center: u, width: 150, height: 26), _voll(const Color(0x55000000)))
      ..drawLine(u.translate(0, -80), u.translate(6, -330), _strich(const Color(0xFF5A3A20), 9));
    const blaetter = [(-300.0, -0.5, 1.0), (-310.0, 0.6, 1.0), (-250.0, -1.15, 1.15), (-240.0, 1.05, 1.15), (-190.0, -1.45, 1.2), (-170.0, 1.35, 1.2), (-128.0, -1.6, 1.0), (-330.0, 0.05, 0.95), (-118.0, 1.65, 0.95)];
    for (final (y, w, m) in blaetter) {
      c
        ..save()
        ..translate(u.dx + 3, u.dy + y)
        ..rotate(w)
        ..scale(m);
      final b = Path()
        ..moveTo(0, 0)
        ..cubicTo(-34, -26, -30, -74, 0, -100)
        ..cubicTo(30, -74, 34, -26, 0, 0);
      c
        ..drawPath(b, Zimmermaler._lauf(const Offset(-30, 0), const Offset(30, 0), const [Color(0xFF4E9A5E), Color(0xFF1F5232)]))
        ..drawLine(const Offset(0, -4), const Offset(0, -92), _strich(const Color(0xAAB9DDAA), 2.4))
        ..restore();
    }
    c
      ..drawPath(Zimmermaler._weg([u.translate(-50, -88), u.translate(50, -88), u.translate(38, 0), u.translate(-38, 0)]), Zimmermaler._lauf(u.translate(-50, 0), u.translate(50, 0), const [Color(0xFFD8794A), Color(0xFF8E3D1E)]))
      ..drawRRect(RRect.fromLTRBR(u.dx - 56, u.dy - 100, u.dx + 56, u.dy - 80, const Radius.circular(4)), _voll(const Color(0xFFC4633A)));
  }

  void _sessel(Canvas c) {
    const f = Color(0xFF3B6A8C), tief = Color(0xFF1E3B52);
    c
      ..drawOval(const Rect.fromLTRB(1370, 860, 1600, 900), _voll(const Color(0x66000000)))
      ..drawPath(
        Path()
          ..moveTo(1412, 800)
          ..cubicTo(1398, 700, 1404, 640, 1432, 622)
          ..cubicTo(1470, 604, 1530, 604, 1560, 622)
          ..cubicTo(1588, 640, 1592, 700, 1580, 800)
          ..close(),
        Zimmermaler._lauf(const Offset(1400, 610), const Offset(1590, 800), const [Color(0xFF6C9DBD), tief]),
      );
    for (final p in const [Offset(1460, 668), Offset(1496, 662), Offset(1532, 668), Offset(1478, 706), Offset(1514, 706)]) {
      c.drawCircle(p, 5, _voll(const Color(0xAA12283A)));
    }
    c
      ..drawRRect(RRect.fromLTRBR(1420, 754, 1572, 806, const Radius.circular(16)), Zimmermaler._lauf(const Offset(0, 754), const Offset(0, 806), const [Color(0xFF7FB0CE), f]))
      ..drawRect(const Rect.fromLTRB(1416, 796, 1576, 866), Zimmermaler._lauf(const Offset(0, 796), const Offset(0, 866), const [f, tief]));
    for (final x in [1382.0, 1566.0]) {
      c.drawRRect(RRect.fromLTRBR(x, 712, x + 44, 868, const Radius.circular(20)), Zimmermaler._lauf(Offset(x, 712), Offset(x + 44, 868), const [Color(0xFF74A6C6), tief]));
    }
    for (final x in [1392.0, 1592.0]) {
      c.drawLine(Offset(x, 868), Offset(x, 888), _strich(const Color(0xFF2A1208), 11));
    }
  }
}
