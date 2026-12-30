import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../stil/stil.dart';
import 'geraet.dart';
import 'stift.dart';
import 'stoffe.dart';

/// Dinge für den Koffer, von oben gesehen. Ein Feld ist zehn Einheiten breit, links oben ist der Ursprung, und jedes füllt genau die Felder, die seine
/// `Packform` belegt.
class Packdinge {
  Packdinge(this.stoffe);

  final Stoffe stoffe;

  static Paint _z(Color f, double b, {bool rund = true}) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = rund ? StrokeCap.round : StrokeCap.butt
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = b
    ..color = f;

  static const _bunt = [0xFF8C4A3A, 0xFF3F6A8A, 0xFF5E7A44, 0xFFB98A35, 0xFF6A5488, 0xFF4A5058];

  void male(Canvas c, String was, {int? farbe, int nr = 0}) {
    final s = Stift(c, 3 + nr), f = farbe == null ? null : Color(farbe);
    switch (was) {
      case 'hemd':
        _hemd(s, f ?? const Color(0xFFECE8DE), nr);
      case 'pullover':
        _pullover(s, f ?? const Color(0xFF7A4038));
      case 'hose':
        _hose(s, f ?? const Color(0xFF45536E));
      case 'stiefel':
        _stiefel(s, f ?? const Color(0xFF5A3A24));
      case 'stiefel2':
        c
          ..translate(20, 0)
          ..scale(-1, 1);
        _stiefel(s, f ?? const Color(0xFF5A3A24));
      case 'schirm':
        _schirm(s, f ?? const Color(0xFF2F4A5E));
      case 'hut':
        _hut(s, f ?? const Color(0xFF3A3438));
      case 'tuch':
        _tuch(s, f ?? const Color(0xFFD9D2C0));
      case 'buch':
        _buch(s, f ?? const Color(0xFF7A3B2C));
      case 'pudding':
        _pudding(s, f ?? const Color(0xFFE2B35A));
      case 'rechnung':
        _rechnung(s);
      case 'zahnbuerste':
        _zahnbuerste(s, f ?? const Color(0xFFB9854A));
      case 'taschenlampe':
        _taschenlampe(s, f ?? const Color(0xFF9A3F33));
      case 'floete':
        _floete(s);
      case 'kamm':
        _kamm(s, f ?? const Color(0xFF7A4A24));
      case 'soldat':
        _soldat(s, f ?? const Color(0xFF2E4E84));
      case 'flasche':
        _flasche(s, f ?? const Color(0xFFF0EBE0));
      case 'teekanne':
        _teekanne(s, f ?? const Color(0xFFE4DCC8));
      case 'kopfhoerer':
        _kopfhoerer(s, f ?? const Color(0xFF34373E));
      case 'ukulele':
        _ukulele(s);
      case 'schal':
        _schal(s, f ?? const Color(0xFF3F6A5A));
      case 'leuchter':
        _leuchter(s);
      case 'teddy':
        _teddy(s, f ?? const Color(0xFFB07C46));
      case 'kaktus':
        _kaktus(s);
      case 'banane':
        _banane(s);
      case 'bumerang':
        _bumerang(s);
      case 'socken':
        _socken(s, f ?? Color(_bunt[nr % _bunt.length]), nr);
      case 'apfel':
        _apfel(s);
      case 'wecker':
        _wecker(s, f ?? const Color(0xFFB34A35));
      case 'ente':
        _ente(s);
      default:
        _ball(s, f ?? const Color(0xFF3F7FA5));
    }
  }

  void _stoff(Stift s, Path p, String art, Color f, {double h = 0.9, double dreh = 0, double rand = 0.5, double mass = 0.6}) {
    s.schatten(p, h: h);
    final b = p.getBounds();
    s.c
      ..drawPath(p, stoffe.pinsel(art, f, dreh: dreh, mass: mass))
      ..drawPath(p, Paint()..shader = const LinearGradient(begin: Alignment(-0.8, -1), end: Alignment(0.8, 1), colors: [Color(0x38FFFFFF), Color(0x00FFFFFF), Color(0x4D000000)], stops: [0, 0.4, 1]).createShader(b))
      ..drawPath(p, _z(ton(f, -0.6), rand));
  }

  void _falte(Canvas c, List<Offset> o, {double b = 0.6, double dunkel = 0.28}) {
    final p = Path()..moveTo(o[0].dx, o[0].dy);
    o.length == 3 ? p.quadraticBezierTo(o[1].dx, o[1].dy, o[2].dx, o[2].dy) : p.lineTo(o[1].dx, o[1].dy);
    c
      ..drawPath(p, _z(Color.fromRGBO(20, 14, 20, dunkel), b))
      ..drawPath(p.shift(Offset(b * 0.8, b * 0.8)), _z(const Color(0x40FFFFFF), b * 0.8));
  }

  /// Schlecht gefaltet: Ein Ärmel schaut heraus.
  void _hemd(Stift s, Color f, int nr) {
    final c = s.c, streif = nr % 3;
    final aermel = Path()
      ..moveTo(17, 20.8)
      ..quadraticBezierTo(24, 20, 29.2, 21.2)
      ..lineTo(29, 28.8)
      ..quadraticBezierTo(23, 29.6, 17, 29)
      ..close();
    s.koerper(aermel, ton(f, -0.05), h: 0.7, kante: 0.3);
    s.koerper(eckPfad(const Offset(27.2, 25), 3.6, 8, 0.8), ton(f, 0.1), h: 0.2, kante: 0.3);
    s.koerper(kreisPfad(const Offset(27.2, 27), 0.6), const Color(0xFFCDBFA0), h: 0.1, kante: 0.1);
    final leib = Path()
      ..moveTo(1, 2.2)
      ..quadraticBezierTo(10, 0.2, 19, 1.6)
      ..quadraticBezierTo(19.8, 14, 19, 28.6)
      ..quadraticBezierTo(10, 29.8, 0.8, 28.4)
      ..quadraticBezierTo(0.2, 15, 1, 2.2)
      ..close();
    s.koerper(leib, f, h: 1, kante: 0.4);
    c
      ..save()
      ..clipPath(leib);
    if (streif > 0) {
      final st = _z(streif == 1 ? const Color(0x666A86A8) : const Color(0x558A6A6A), 0.55);
      for (var x = 1.6; x < 20; x += 2.1) {
        c.drawLine(Offset(x, 0), Offset(x + (nr.isEven ? 0.8 : -0.5), 30), st);
      }
    }
    // Falten, die niemand wollte.
    _falte(c, const [Offset(2, 12), Offset(8, 15), Offset(18, 11.5)]);
    _falte(c, const [Offset(3, 21), Offset(9, 18.6), Offset(18.6, 22.4)]);
    _falte(c, const [Offset(4, 26), Offset(8, 24), Offset(13, 27.4)], b: 0.45);
    c.restore();
    c.drawLine(const Offset(10, 6), const Offset(10.2, 28.6), _z(const Color(0x40000000), 0.4));
    for (var y = 9.0; y < 28; y += 5.4) {
      c
        ..drawCircle(Offset(10.1, y), 0.75, Paint()..color = const Color(0xFFFBF6EA))
        ..drawCircle(Offset(10.1, y), 0.75, _z(const Color(0x80604A30), 0.2));
    }
    for (final v in const [-1.0, 1.0]) {
      final k = Path()
        ..moveTo(10, 3.4)
        ..lineTo(10 + v * 5.6, 0.9)
        ..lineTo(10 + v * 6.4, 4.4)
        ..lineTo(10 + v * 2.6, 8.2)
        ..close();
      s.koerper(k, ton(f, 0.12), h: 0.35, kante: 0.35);
    }
    c.drawPath(ovalPfad(const Offset(10, 2.4), 7, 2.4), Paint()..color = const Color(0x4D3A2A20));
  }

  void _pullover(Stift s, Color f) {
    final c = s.c, p = Path()
      ..moveTo(2, 1.6)
      ..quadraticBezierTo(10, 0.4, 18, 1.6)
      ..quadraticBezierTo(19.8, 2.4, 19.4, 5)
      ..lineTo(19.2, 27)
      ..quadraticBezierTo(18.8, 29.2, 17, 29.2)
      ..quadraticBezierTo(10, 29.8, 3, 29.2)
      ..quadraticBezierTo(1, 29, 0.8, 27)
      ..lineTo(0.6, 5)
      ..quadraticBezierTo(0.4, 2.4, 2, 1.6)
      ..close();
    _stoff(s, p, 'strick', f, h: 1.5);
    c
      ..save()
      ..clipPath(p)
      ..drawRect(const Rect.fromLTRB(0, 25.4, 20, 30), Paint()..color = const Color(0x2E000000));
    for (var x = 0.8; x < 20; x += 1.5) {
      c.drawLine(Offset(x, 25.8), Offset(x, 30), _z(ton(f, 0.24), 0.6));
    }
    _falte(c, const [Offset(4.6, 8), Offset(5.6, 17), Offset(4.6, 25)], b: 0.9);
    _falte(c, const [Offset(15.4, 8), Offset(14.6, 17), Offset(15.4, 25)], b: 0.9);
    c.restore();
    final kragen = Path()
      ..moveTo(4.6, 2.4)
      ..quadraticBezierTo(10, 9.6, 15.4, 2.4);
    c
      ..drawPath(kragen, _z(ton(f, -0.6), 3.4))
      ..drawPath(kragen, _z(ton(f, 0.04), 2.6));
    for (final m in kragen.computeMetrics()) {
      for (var d = 0.4; d < m.length; d += 1.2) {
        final t = m.getTangentForOffset(d)!, n = Offset(-t.vector.dy, t.vector.dx) * 1.1;
        c.drawLine(t.position - n, t.position + n, _z(ton(f, 0.3), 0.4));
      }
    }
    c.drawPath(ovalPfad(const Offset(10, 2.6), 9, 2.6), Paint()..color = const Color(0x66201010));
  }

  void _hose(Stift s, Color f) {
    final c = s.c, p = Path()
      ..moveTo(0.8, 1.2)
      ..quadraticBezierTo(20, 0.2, 39, 1)
      ..quadraticBezierTo(39.8, 5, 39, 9.2)
      ..lineTo(20.6, 9.6)
      ..quadraticBezierTo(19.6, 9.8, 19.4, 11)
      ..lineTo(19, 19)
      ..quadraticBezierTo(10, 19.8, 0.9, 19)
      ..close();
    _stoff(s, p, 'jeans', f, h: 1.2);
    c
      ..save()
      ..clipPath(p)
      ..drawRect(const Rect.fromLTRB(0, 0, 4, 20), Paint()..color = const Color(0x33000000))
      ..drawLine(const Offset(4, 0), const Offset(4, 20), _z(ton(f, 0.5).withValues(alpha: 0.7), 0.4))
      ..drawLine(const Offset(36, 0), const Offset(36, 10), _z(ton(f, 0.5).withValues(alpha: 0.7), 0.4))
      ..drawPath(
        Path()
          ..moveTo(4.4, 11)
          ..quadraticBezierTo(9, 10.6, 10, 4),
        _z(ton(f, 0.5).withValues(alpha: 0.7), 0.4),
      );
    _falte(c, const [Offset(20, 9.6), Offset(12, 10.6), Offset(4, 10)], b: 0.8);
    _falte(c, const [Offset(18, 5), Offset(28, 4), Offset(38, 5.4)], b: 0.5);
    c.restore();
    for (final y in const [3.4, 15.4]) {
      s.koerper(eckPfad(Offset(2.4, y), 3.8, 1.3, 0.3), ton(f, -0.1), h: 0.2, kante: 0.2);
    }
    s.metall(kreisPfad(const Offset(2.4, 9.4), 1.1), const Color(0xFFC79A3F), h: 0.2);
  }

  void _stiefel(Stift s, Color f) {
    final c = s.c, sohle = Path()
      ..moveTo(1, 26.4)
      ..lineTo(1, 29)
      ..lineTo(6.4, 29)
      ..lineTo(7, 28)
      ..lineTo(12, 29.2)
      ..quadraticBezierTo(17, 29.8, 19.4, 28.4)
      ..lineTo(19.4, 26)
      ..close();
    s.koerper(sohle, const Color(0xFF2A211C), h: 0.8, kante: 0.3);
    final schaft = Path()
      ..moveTo(1.2, 1.4)
      ..quadraticBezierTo(5, 0.4, 9, 1.2)
      ..lineTo(8.8, 15)
      ..quadraticBezierTo(9.4, 20, 14, 20.8)
      ..quadraticBezierTo(19.6, 22, 19.4, 27.2)
      ..lineTo(1, 27.2)
      ..quadraticBezierTo(0.4, 14, 1.2, 1.4)
      ..close();
    s.koerper(schaft, f, glanz: 0.34, h: 1.2, kante: 0.4);
    c
      ..drawPath(ovalPfad(const Offset(5.1, 2), 7.4, 2.2), Paint()..color = const Color(0xFF1C1410))
      ..drawPath(
        Path()
          ..moveTo(9, 15)
          ..quadraticBezierTo(5, 18, 1, 17),
        _z(const Color(0x66000000), 0.7),
      )
      ..drawPath(
        Path()
          ..moveTo(13.4, 21)
          ..quadraticBezierTo(12, 24, 13.6, 27),
        _z(const Color(0x59000000), 0.6),
      )
      ..drawPath(
        Path()
          ..moveTo(2.6, 5)
          ..quadraticBezierTo(2.2, 11, 2.8, 16),
        _z(const Color(0x66FFFFFF), 0.9),
      )
      ..drawPath(
        Path()
          ..moveTo(15, 22.6)
          ..quadraticBezierTo(17.6, 23.4, 17.9, 25.2),
        _z(const Color(0x73FFFFFF), 0.8),
      );
    s.strang(Path()..moveTo(1.4, 1.6)..quadraticBezierTo(-0.2, 4.6, 2, 5.6), ton(f, -0.2), 0.9);
  }

  void _schirm(Stift s, Color f) {
    final c = s.c;
    s
      ..strang(
        Path()
          ..moveTo(26, 5)
          ..lineTo(33, 5)
          ..cubicTo(37.4, 5, 36.8, 9, 36.6, 13)
          ..cubicTo(36.4, 18.6, 31.4, 19, 31.8, 14.8),
        const Color(0xFF8A5A2E),
        2.6,
        h: 1,
      )
      ..metall(vieleck(const [Offset(0.6, 5), Offset(4, 4.3), Offset(4, 5.7)]), const Color(0xFFB9BCC0), h: 0.4);
    final p = Path()
      ..moveTo(3, 4.4)
      ..quadraticBezierTo(14, 1.6, 26.4, 0.9)
      ..lineTo(27.6, 2.8)
      ..lineTo(26.8, 5)
      ..lineTo(27.8, 7)
      ..lineTo(26.4, 9.1)
      ..quadraticBezierTo(14, 8.4, 3, 5.6)
      ..close();
    s.koerper(p, f, h: 1.1, glanz: 0.26, kante: 0.35);
    c
      ..drawPath(
        Path()
          ..moveTo(4, 5)
          ..lineTo(26.6, 5)
          ..moveTo(4, 4.7)
          ..quadraticBezierTo(16, 2.8, 27, 2.8)
          ..moveTo(4, 5.3)
          ..quadraticBezierTo(16, 7.2, 27, 7.2),
        _z(const Color(0x59000000), 0.5),
      )
      ..drawLine(const Offset(18, 1.4), const Offset(19, 8.8), _z(ton(f, 0.35), 1.3))
      ..drawCircle(const Offset(18.6, 5.2), 0.9, Paint()..color = const Color(0xFFD9B45A));
  }

  void _hut(Stift s, Color f) {
    final c = s.c, krempe = Path()
      ..moveTo(0.8, 15)
      ..quadraticBezierTo(4, 11.6, 15, 11.6)
      ..quadraticBezierTo(26, 11.6, 29.2, 15)
      ..quadraticBezierTo(27, 19.2, 15, 19.2)
      ..quadraticBezierTo(3, 19.2, 0.8, 15)
      ..close();
    s.koerper(krempe, f, h: 1.2, glanz: 0.3, kante: 0.4);
    c.drawPath(ovalPfad(const Offset(15, 14.6), 19, 4), Paint()..color = const Color(0x66000000));
    final krone = Path()
      ..moveTo(10.6, 14.6)
      ..lineTo(10.8, 5)
      ..cubicTo(10.8, 0.6, 19.2, 0.6, 19.2, 5)
      ..lineTo(19.4, 14.6)
      ..quadraticBezierTo(15, 16.4, 10.6, 14.6)
      ..close();
    s.koerper(krone, f, h: 0.8, glanz: 0.36, kante: 0.4);
    final band = Path()
      ..moveTo(10.6, 11)
      ..quadraticBezierTo(15, 12.8, 19.4, 11)
      ..lineTo(19.4, 14.4)
      ..quadraticBezierTo(15, 16.2, 10.6, 14.4)
      ..close();
    s.koerper(band, const Color(0xFF8C3F32), h: 0, kante: 0.2);
    c.drawPath(
      Path()
        ..moveTo(12.4, 4)
        ..quadraticBezierTo(12, 7, 12.2, 9.6),
      _z(const Color(0x59FFFFFF), 0.9),
    );
  }

  void _tuch(Stift s, Color f) {
    final c = s.c;
    _stoff(s, eckPfad(const Offset(10.3, 10.4), 18, 18, 1.4), 'leinwand', ton(f, -0.12), h: 1, mass: 0.35);
    final p = eckPfad(const Offset(9.8, 9.7), 18, 17.8, 1.4);
    _stoff(s, p, 'leinwand', f, h: 0.4, mass: 0.35);
    c
      ..save()
      ..clipPath(p);
    final st = Paint()..color = const Color(0x8C3F6A9A);
    for (final x in const [3.2, 14.2]) {
      c
        ..drawRect(Rect.fromLTWH(x, 0, 1.6, 20), st)
        ..drawRect(Rect.fromLTWH(x + 2.2, 0, 0.5, 20), st)
        ..drawRect(Rect.fromLTWH(0, x, 20, 1.6), st)
        ..drawRect(Rect.fromLTWH(0, x + 2.2, 20, 0.5), st);
    }
    _falte(c, const [Offset(1, 10), Offset(10, 10.8), Offset(19, 9.8)], b: 0.7);
    c.restore();
    // Eine umgeschlagene Ecke.
    final ecke = Path()
      ..moveTo(18.8, 13)
      ..lineTo(18.8, 18.6)
      ..lineTo(13, 18.6)
      ..close();
    c.drawPath(ecke, Paint()..color = const Color(0x33000000));
    s.koerper(
      Path()
        ..moveTo(18.8, 13)
        ..quadraticBezierTo(13.6, 13, 13, 18.6)
        ..close(),
      ton(f, 0.16),
      h: 0.3,
      kante: 0.3,
    );
  }

  void _buch(Stift s, Color f) {
    final c = s.c;
    s
      ..koerper(eckPfad(const Offset(10.5, 10.4), 18, 18, 0.8), const Color(0xFFE9DFC6), h: 1.4, kante: 0.3)
      ..koerper(eckPfad(const Offset(10, 9.8), 18.2, 18.2, 1), f, h: 0.4, glanz: 0.22, kante: 0.4)
      ..koerper(eckPfad(const Offset(2.4, 9.8), 3, 18.2, 0.8), ton(f, -0.28), h: 0, kante: 0.2)
      ..linie(eckPfad(const Offset(11.4, 9.8), 12.6, 15.2, 0.6), const Color(0xFFD9B45A), 0.45);
    for (final (y, b) in const [(6.0, 8.0), (8.2, 5.6)]) {
      c.drawLine(Offset(11.4 - b / 2, y), Offset(11.4 + b / 2, y), _z(const Color(0xFFE6C878), 0.9));
    }
    c.drawPath(vieleck([for (var i = 0; i < 10; i++) const Offset(11.4, 13) + Offset(math.sin(i * math.pi / 5), -math.cos(i * math.pi / 5)) * (i.isEven ? 2.4 : 1)]), Paint()..color = const Color(0xFFE6C878));
    s.koerper(vieleck(const [Offset(15, 18.4), Offset(16.8, 18.4), Offset(16.8, 20.4), Offset(15.9, 19.6), Offset(15, 20.4)]), const Color(0xFF3F6A9A), h: 0.2, kante: 0.1);
  }

  void _pudding(Stift s, Color f) {
    final c = s.c;
    s
      ..koerper(kreisPfad(const Offset(10, 10), 9.4), const Color(0xFFF1EDE2), h: 1.2, kante: 0.4)
      ..linie(kreisPfad(const Offset(10, 10), 8.2), const Color(0xFF5E86A8), 0.4)
      ..koerper(s.klecks(const Offset(10.2, 10.4), 7.2, 6.9, ecken: 11, unruhe: 0.1), const Color(0xFF7A3F1E), h: 0.2, kante: 0.2);
    // Von oben: ein geriffelter Rand und eine glatte Kuppe.
    final rand = <Offset>[for (var i = 0; i < 48; i++) const Offset(10, 9.6) + Offset(math.cos(i * math.pi / 24), math.sin(i * math.pi / 24)) * (5.4 + 0.5 * math.cos(i * math.pi / 2))];
    s
      ..koerper(vieleck(rand), f, h: 0.9, glanz: 0.3, kante: 0.3)
      ..koerper(kreisPfad(const Offset(10, 9.2), 3.7), ton(f, 0.12), h: 0.2, glanz: 0.4, kante: 0.2)
      ..koerper(kreisPfad(const Offset(10.2, 9.2), 1.2), const Color(0xFFB23A3A), h: 0.4, glanz: 0.5, kante: 0.1);
    for (var i = 0; i < 12; i++) {
      final r = Offset(math.cos(i * math.pi / 6), math.sin(i * math.pi / 6));
      c.drawLine(const Offset(10, 9.4) + r * 4, const Offset(10, 9.6) + r * 5.4, _z(ton(f, -0.4).withValues(alpha: 0.6), 0.4));
    }
    c.drawArc(const Rect.fromLTWH(7.2, 6.2, 5.6, 5.6), 3.4, 1.1, false, _z(const Color(0x99FFFFFF), 0.7));
  }

  void _rechnung(Stift s) {
    final c = s.c;
    c
      ..save()
      ..translate(10, 10)
      ..rotate(-0.04)
      ..translate(-10, -10);
    s.papier(eckPfad(const Offset(10, 10), 16.6, 18.4, 0.3), const Color(0xFFF3ECD8), h: 0.6, fasern: 12);
    c.drawLine(const Offset(5, 4), const Offset(15, 4), _z(const Color(0xFF3A3448), 1));
    for (var i = 0; i < 5; i++) {
      final y = 7.0 + i * 1.8;
      c
        ..drawLine(Offset(3.6, y), Offset(9.6 + (i * 5 % 3), y), _z(const Color(0x995A5468), 0.5))
        ..drawLine(Offset(14, y), Offset(16.2, y), _z(const Color(0x995A5468), 0.5));
    }
    c
      ..drawLine(const Offset(12.4, 15.8), const Offset(16.6, 15.8), _z(const Color(0xFF3A3448), 0.4))
      ..drawLine(const Offset(12.8, 17), const Offset(16.4, 17), _z(const Color(0xFF3A3448), 0.8));
    // Eine Tasse mit Sprung.
    c
      ..drawPath(Path()..moveTo(4, 14.4)..lineTo(4.6, 17.4)..lineTo(7.8, 17.4)..lineTo(8.4, 14.4)..close(), _z(const Color(0xFF4A6A9A), 0.45))
      ..drawPath(Path()..moveTo(6.4, 14.4)..lineTo(5.8, 15.6)..lineTo(6.8, 16.2)..lineTo(6.2, 17.4), _z(const Color(0xFF4A6A9A), 0.35))
      ..restore();
  }

  void _zahnbuerste(Stift s, Color f) {
    final c = s.c, griff = Path()
      ..moveTo(1, 5.4)
      ..cubicTo(1, 3.2, 5, 3.6, 9, 4)
      ..cubicTo(14, 4.6, 16, 4.4, 20, 4.4)
      ..lineTo(28, 4.2)
      ..quadraticBezierTo(29.4, 5.2, 28, 6.4)
      ..lineTo(20, 6.4)
      ..cubicTo(15, 6.4, 13, 7.2, 8, 7.2)
      ..cubicTo(4, 7.4, 1, 7.6, 1, 5.4)
      ..close();
    s.koerper(griff, f, h: 0.9, glanz: 0.35, kante: 0.35);
    for (var i = 0; i < 6; i++) {
      s.koerper(eckPfad(Offset(21.4 + i * 1.25, 3), 1, 3, 0.3), const Color(0xFFF6F0E0), h: 0.25, kante: 0.12);
    }
    c
      ..drawCircle(const Offset(3, 5.4), 0.6, Paint()..color = const Color(0xCC20140A))
      ..drawLine(const Offset(5, 4.6), const Offset(12, 5), _z(const Color(0x66FFFFFF), 0.5));
  }

  void _taschenlampe(Stift s, Color f) {
    final c = s.c;
    s
      ..koerper(eckPfad(const Offset(11, 5), 19.6, 5.4, 1.4), f, h: 1, glanz: 0.4, kante: 0.35)
      ..metall(eckPfad(const Offset(2.4, 5), 2.6, 5.8, 0.8), const Color(0xFFC9CCD0), h: 0.4)
      ..metall(vieleck(const [Offset(20, 2.2), Offset(24.4, 0.9), Offset(28.6, 0.9), Offset(28.6, 9.1), Offset(24.4, 9.1), Offset(20, 7.8)]), const Color(0xFFC9CCD0), h: 1)
      ..koerper(ovalPfad(const Offset(28.4, 5), 1.7, 7), const Color(0xFFFFE9A8), h: 0, glanz: 0.6, kante: 0.2)
      ..koerper(eckPfad(const Offset(14, 3.6), 3.4, 1.6, 0.7), const Color(0xFF24262C), h: 0.3, kante: 0.2);
    for (var x = 5.4; x < 11; x += 1.3) {
      c.drawLine(Offset(x, 2.6), Offset(x, 7.4), _z(const Color(0x40000000), 0.4));
    }
  }

  void _floete(Stift s) {
    const holz = Color(0xFFA8683A);
    final c = s.c, p = Path()
      ..moveTo(0.8, 4.6)
      ..lineTo(5, 2.9)
      ..lineTo(38.6, 3.3)
      ..quadraticBezierTo(39.4, 5, 38.6, 6.7)
      ..lineTo(5, 7.1)
      ..lineTo(0.8, 6.6)
      ..close();
    s.koerper(p, holz, h: 1, glanz: 0.34, kante: 0.35);
    for (final x in const [6.0, 14.4, 31.0]) {
      s.koerper(eckPfad(Offset(x, 5), 1.6, 5.2, 0.5), ton(holz, -0.3), h: 0.2, kante: 0.2);
    }
    c.drawPath(vieleck(const [Offset(8, 4), Offset(11, 4.2), Offset(11, 5.8), Offset(8, 6)]), Paint()..color = const Color(0xFF24140A));
    for (final x in const [17.6, 20.4, 23.2, 26.0, 28.4, 34.6]) {
      c
        ..drawCircle(Offset(x, 4.8), 0.78, Paint()..color = const Color(0xFF24140A))
        ..drawCircle(Offset(x, 4.8), 0.78, _z(const Color(0x59FFE0B0), 0.2));
    }
  }

  void _kamm(Stift s, Color f) {
    s.koerper(eckPfad(const Offset(10, 3), 18.4, 3.6, 1.4), f, h: 0.7, glanz: 0.4, kante: 0.3);
    for (var i = 0; i < 17; i++) {
      s.koerper(eckPfad(Offset(1.7 + i * 1.04, 6.6), 0.62, 5, 0.25), f, h: 0.25, glanz: 0.3, kante: 0.08);
    }
  }

  void _soldat(Stift s, Color f) {
    final c = s.c;
    s
      ..koerper(eckPfad(const Offset(5, 18.4), 8, 2, 0.5), const Color(0xFF5A6A4A), h: 0.6, kante: 0.25)
      ..koerper(eckPfad(const Offset(3.9, 15), 2, 5.4, 0.5), const Color(0xFFE9E2D0), h: 0.4, kante: 0.2)
      ..koerper(eckPfad(const Offset(6.1, 15), 2, 5.4, 0.5), const Color(0xFFE9E2D0), h: 0.4, kante: 0.2)
      ..koerper(eckPfad(const Offset(5, 10.4), 5.6, 5.4, 1.2), f, h: 0.6, glanz: 0.3, kante: 0.25)
      ..koerper(eckPfad(const Offset(1.7, 10.6), 1.6, 4.8, 0.7), f, h: 0.4, kante: 0.2)
      ..koerper(eckPfad(const Offset(8.3, 10.6), 1.6, 4.8, 0.7), f, h: 0.4, kante: 0.2);
    c
      ..drawLine(const Offset(2.8, 8.2), const Offset(7.2, 12.6), _z(const Color(0xFFF2ECDC), 0.7))
      ..drawLine(const Offset(7.2, 8.2), const Offset(2.8, 12.6), _z(const Color(0xFFF2ECDC), 0.7))
      ..drawCircle(const Offset(5, 10.4), 0.6, Paint()..color = const Color(0xFFD9A93C));
    s
      ..koerper(kreisPfad(const Offset(5, 6), 1.8), const Color(0xFFE6BE9C), h: 0.3, kante: 0.15)
      ..koerper(eckPfad(const Offset(5, 3), 4.2, 4.6, 0.8), const Color(0xFF23242A), h: 0.5, glanz: 0.3, kante: 0.2)
      ..koerper(kreisPfad(const Offset(5, 0.9), 0.7), const Color(0xFFE2B33C), h: 0.1, kante: 0.1)
      ..strang(Path()..moveTo(8.8, 3)..lineTo(8.8, 16), const Color(0xFF7A5430), 0.8, h: 0.4)
      ..strang(Path()..moveTo(8.8, 0.8)..lineTo(8.8, 4), const Color(0xFFC9CCD0), 0.45, h: 0.2);
    c
      ..drawCircle(const Offset(4.3, 5.9), 0.24, Paint()..color = const Color(0xFF2A1C14))
      ..drawCircle(const Offset(5.7, 5.9), 0.24, Paint()..color = const Color(0xFF2A1C14))
      ..drawArc(const Rect.fromLTWH(4.2, 5.8, 1.6, 1.3), 0.4, 2.3, false, _z(const Color(0xFF8A4A34), 0.24));
  }

  void _flasche(Stift s, Color f) {
    final c = s.c, p = Path()
      ..moveTo(3.7, 3)
      ..lineTo(6.3, 3)
      ..lineTo(6.3, 6)
      ..quadraticBezierTo(8.8, 7, 8.8, 10)
      ..lineTo(8.8, 18)
      ..quadraticBezierTo(8.6, 19.2, 7.4, 19.2)
      ..lineTo(2.6, 19.2)
      ..quadraticBezierTo(1.4, 19.2, 1.2, 18)
      ..lineTo(1.2, 10)
      ..quadraticBezierTo(1.2, 7, 3.7, 6)
      ..close();
    s
      ..koerper(p, f, h: 1, glanz: 0.4, kante: 0.35)
      ..koerper(eckPfad(const Offset(5, 1.9), 3.4, 2.4, 0.5), const Color(0xFF3F6A9A), h: 0.3, kante: 0.2)
      ..koerper(eckPfad(const Offset(5, 13.4), 7, 6, 0.4), const Color(0xFF4F7FAE), h: 0.1, kante: 0.15);
    // Ein Tropfen auf dem Etikett: Milch.
    c
      ..drawPath(
        Path()
          ..moveTo(5, 11.2)
          ..quadraticBezierTo(7, 13.6, 6.4, 14.6)
          ..quadraticBezierTo(5, 16.2, 3.6, 14.6)
          ..quadraticBezierTo(3, 13.6, 5, 11.2)
          ..close(),
        Paint()..color = const Color(0xFFF8F5EC),
      )
      ..drawLine(const Offset(2.3, 9.4), const Offset(2.3, 17.4), _z(const Color(0x80FFFFFF), 0.6));
  }

  void _teekanne(Stift s, Color f) {
    final c = s.c;
    s
      ..strang(
        Path()
          ..moveTo(15, 15)
          ..cubicTo(22, 17.6, 23, 13, 28.4, 12.2),
        f,
        3.4,
        h: 0.9,
      )
      ..koerper(ovalPfad(const Offset(28.6, 12.3), 1.4, 3.6), ton(f, -0.1), h: 0, kante: 0.2)
      ..strang(
        Path()
          ..moveTo(4, 6)
          ..cubicTo(-0.6, 6.6, -0.4, 15.6, 4, 16),
        ton(f, -0.12),
        1.9,
        h: 0.7,
      )
      ..koerper(kreisPfad(const Offset(10.6, 10.6), 8.4), f, h: 1.3, glanz: 0.34, kante: 0.4)
      ..koerper(kreisPfad(const Offset(10.6, 9.6), 4.8), ton(f, 0.08), h: 0.4, glanz: 0.3, kante: 0.3)
      ..koerper(kreisPfad(const Offset(10.6, 9.2), 1.5), const Color(0xFF4A6E9A), h: 0.7, glanz: 0.5, kante: 0.2);
    for (var i = 0; i < 9; i++) {
      final w = i * math.pi * 2 / 9 + 0.2, o = const Offset(10.6, 10.4) + Offset(math.cos(w), math.sin(w)) * 6.6;
      for (var k = 0; k < 5; k++) {
        c.drawCircle(o + Offset(math.cos(k * 1.257), math.sin(k * 1.257)) * 0.7, 0.42, Paint()..color = const Color(0xFF4A6E9A));
      }
      c.drawCircle(o, 0.36, Paint()..color = const Color(0xFFE2B33C));
    }
    c.drawArc(const Rect.fromLTWH(4, 4, 13, 13), 3.5, 0.9, false, _z(const Color(0x99FFFFFF), 0.8));
  }

  void _kopfhoerer(Stift s, Color f) {
    final buegel = Path()
      ..moveTo(4.6, 13)
      ..cubicTo(3, 1.6, 10, 2.6, 15, 2.6)
      ..cubicTo(20, 2.6, 27, 1.6, 25.4, 13);
    s
      ..strang(buegel, f, 3.4, h: 1)
      ..strang(
        Path()
          ..moveTo(8.6, 4.2)
          ..quadraticBezierTo(15, 2.4, 21.4, 4.2),
        ton(f, 0.22),
        2,
        h: 0.2,
      );
    for (final x in const [4.8, 25.2]) {
      s
        ..koerper(eckPfad(Offset(x, 14), 8.2, 10.6, 3.6), f, h: 1.1, glanz: 0.3, kante: 0.35)
        ..koerper(eckPfad(Offset(x, 14), 5.6, 8, 2.6), const Color(0xFF6E4A3A), h: 0.2, glanz: 0.3, kante: 0.2);
      for (var i = -1; i < 2; i++) {
        s.c.drawLine(Offset(x - 1.4, 14 + i * 1.7), Offset(x + 1.4, 14 + i * 1.7), _z(const Color(0x73000000), 0.6));
      }
    }
  }

  void _ukulele(Stift s) {
    const holz = Color(0xFFC08A4A), dunkel = Color(0xFF5A3A22);
    final c = s.c;
    s
      ..koerper(vieleck(const [Offset(15, 13.4), Offset(33, 13.7), Offset(33, 16.5), Offset(15, 16.8)]), dunkel, h: 0.9, glanz: 0.24, kante: 0.3)
      ..koerper(vieleck(const [Offset(32.6, 12.6), Offset(38.8, 12), Offset(39.2, 18), Offset(32.6, 17.6)]), holz, h: 0.8, kante: 0.3);
    final leib = Path()
      ..moveTo(1, 10.6)
      ..cubicTo(1, 3, 6.6, 1, 9.8, 3.6)
      ..cubicTo(11.4, 5, 12.6, 5, 14, 4.8)
      ..cubicTo(18.6, 4.4, 19.6, 10, 19.4, 14)
      ..cubicTo(19.2, 19.4, 14.4, 19.4, 12.4, 17.6)
      ..cubicTo(11, 16.8, 9.8, 17.6, 8.6, 18.4)
      ..cubicTo(4.4, 20.4, 1, 17, 1, 10.6)
      ..close();
    s
      ..koerper(leib, holz, h: 1.4, glanz: 0.3, kante: 0.45)
      ..linie(leib, dunkel, 0.7)
      ..koerper(kreisPfad(const Offset(12.8, 13.4), 2.5), const Color(0xFF1C120A), h: 0, kante: 0)
      ..linie(kreisPfad(const Offset(12.8, 13.4), 3), const Color(0xFFE6C890), 0.4)
      ..koerper(gedreht(eckPfad(Offset.zero, 1.3, 6, 0.4), 0.05, const Offset(5.6, 12.4)), dunkel, h: 0.3, kante: 0.2);
    for (var i = 0; i < 4; i++) {
      c.drawLine(Offset(5.6, 10.8 + i * 1.1), Offset(36, 13.9 + i * 0.75), _z(const Color(0xE6F4EEDC), 0.2));
    }
    for (var x = 20.6; x < 32; x += 2.6) {
      c.drawLine(Offset(x, 13.6), Offset(x, 16.6), _z(const Color(0xFFD9C08A), 0.35));
    }
    for (final (x, y) in const [(34.4, 11.4), (37.4, 11.2), (34.4, 18.4), (37.4, 18.6)]) {
      s.metall(kreisPfad(Offset(x, y), 0.8), const Color(0xFFD8DADC), h: 0.2);
    }
  }

  void _schal(Stift s, Color f) {
    final c = s.c, p = Path()
      ..moveTo(2, 1)
      ..lineTo(17.4, 0.9)
      ..quadraticBezierTo(19.4, 1, 19.3, 3)
      ..lineTo(19.2, 10.8)
      ..lineTo(28, 10.8)
      ..lineTo(28, 19.1)
      ..lineTo(12.8, 19.2)
      ..quadraticBezierTo(10.8, 19, 10.8, 17)
      ..lineTo(10.8, 9.2)
      ..lineTo(2, 9.2)
      ..close();
    // Fransen an beiden Enden.
    for (var i = 0; i < 7; i++) {
      c
        ..drawLine(Offset(2.2, 1.7 + i * 1.15), Offset(0.4, 1.6 + i * 1.2), _z(ton(f, 0.2), 0.7))
        ..drawLine(Offset(27.8, 11.5 + i * 1.15), Offset(29.6, 11.6 + i * 1.15), _z(ton(f, -0.05), 0.7));
    }
    _stoff(s, p, 'strick', f, h: 1.2);
    c
      ..save()
      ..clipPath(p);
    for (final x in const [5.0, 23.4]) {
      c
        ..drawRect(Rect.fromLTWH(x, 0, 1.6, 20), Paint()..color = const Color(0xB3EDE3C8))
        ..drawRect(Rect.fromLTWH(x + 2.4, 0, 0.7, 20), Paint()..color = const Color(0xB3EDE3C8));
    }
    _falte(c, const [Offset(19.2, 10.6), Offset(15, 10), Offset(10.8, 9.4)], b: 1);
    _falte(c, const [Offset(11.6, 2), Offset(13.4, 5), Offset(12, 8.6)], b: 0.6);
    _falte(c, const [Offset(17.6, 12), Offset(16.4, 15), Offset(18, 18.4)], b: 0.6);
    c.restore();
  }

  void _leuchter(Stift s) {
    const silber = Color(0xFFC3C8CE);
    s
      ..metall(eckPfad(const Offset(15, 28), 8.4, 2.6, 1), silber, h: 0.9)
      ..metall(vieleck(const [Offset(12.6, 27), Offset(13.8, 23.6), Offset(16.2, 23.6), Offset(17.4, 27)]), silber, h: 0.4)
      ..strang(Path()..moveTo(15, 24)..lineTo(15, 8), silber, 2, h: 0.8)
      ..strang(
        Path()
          ..moveTo(5, 7.6)
          ..cubicTo(5, 14, 25, 14, 25, 7.6),
        silber,
        1.7,
        h: 0.8,
      )
      ..metall(kreisPfad(const Offset(15, 15.8), 1.9), silber, h: 0.3)
      ..metall(kreisPfad(const Offset(15, 20.6), 1.5), silber, h: 0.3);
    for (final x in const [5.0, 15.0, 25.0]) {
      s
        ..koerper(eckPfad(Offset(x, 3.8), 2.3, 5, 0.4), const Color(0xFFF6F0DC), h: 0.5, kante: 0.2)
        ..metall(eckPfad(Offset(x, 7), 4.8, 1.8, 0.7), silber, h: 0.4)
        ..strang(Path()..moveTo(x, 1.6)..lineTo(x + 0.2, 0.6), const Color(0xFF2A2020), 0.35, h: 0);
    }
  }

  void _teddy(Stift s, Color f) {
    final c = s.c, hell = ton(f, 0.35);
    for (final x in const [4.6, 25.4]) {
      s
        ..koerper(gedreht(ovalPfad(Offset.zero, 9, 6.4), x < 10 ? 0.14 : -0.14, Offset(x + (x < 10 ? 1 : -1), 14.6)), f, h: 1, kante: 0.3)
        ..koerper(kreisPfad(Offset(x < 10 ? 3.2 : 26.8, 14.4), 1.5), hell, h: 0, kante: 0.1);
    }
    for (final x in const [12.4, 17.6]) {
      s
        ..koerper(ovalPfad(Offset(x, 25.4), 5, 8), f, h: 0.9, kante: 0.3)
        ..koerper(ovalPfad(Offset(x, 27.2), 3, 3.4), hell, h: 0, kante: 0.1);
    }
    s
      ..koerper(ovalPfad(const Offset(15, 16.4), 11, 12.6), f, h: 1.1, kante: 0.35)
      ..koerper(ovalPfad(const Offset(15, 17), 6.4, 8), hell, h: 0, kante: 0.15);
    for (final x in const [11.4, 18.6]) {
      s
        ..koerper(kreisPfad(Offset(x, 2.7), 1.9), f, h: 0.5, kante: 0.25)
        ..koerper(kreisPfad(Offset(x, 2.8), 1), hell, h: 0, kante: 0);
    }
    s
      ..koerper(kreisPfad(const Offset(15, 5.8), 4.7), f, h: 0.8, kante: 0.35)
      ..koerper(ovalPfad(const Offset(15, 7.4), 3.6, 2.8), hell, h: 0, kante: 0.1);
    final schwarz = Paint()..color = const Color(0xFF1E1610);
    c
      ..drawCircle(const Offset(13.2, 5), 0.6, schwarz)
      ..drawCircle(const Offset(16.8, 5), 0.6, schwarz)
      ..drawOval(Rect.fromCenter(center: const Offset(15, 6.6), width: 1.5, height: 1), schwarz)
      ..drawArc(const Rect.fromLTWH(13.9, 6.6, 2.2, 1.6), 0.5, 2.1, false, _z(const Color(0xFF1E1610), 0.3))
      ..drawPath(Path()..moveTo(12, 10.6)..lineTo(15, 11.6)..lineTo(12, 13)..close(), Paint()..color = const Color(0xFF3F6A9A))
      ..drawPath(Path()..moveTo(18, 10.6)..lineTo(15, 11.6)..lineTo(18, 13)..close(), Paint()..color = const Color(0xFF3F6A9A))
      ..drawCircle(const Offset(15, 11.7), 0.7, Paint()..color = const Color(0xFF2E4E78));
  }

  void _kaktus(Stift s) {
    const gruen = Color(0xFF4F7F48);
    final c = s.c, leib = Path()
      ..moveTo(5, 4.6)
      ..lineTo(5, 12)
      ..quadraticBezierTo(5, 15.4, 9, 15.4)
      ..lineTo(21, 15.4)
      ..quadraticBezierTo(25, 15.4, 25, 12)
      ..lineTo(25, 4.6)
      ..moveTo(15, 14)
      ..lineTo(15, 23);
    s.strang(leib, gruen, 7.2, h: 1.1);
    for (final v in const [-1.8, 0.0, 1.8]) {
      c.drawPath(
        Path()
          ..moveTo(5 + v, 3.4)
          ..lineTo(5 + v, 12.4)
          ..moveTo(25 + v, 3.4)
          ..lineTo(25 + v, 12.4)
          ..moveTo(9, 15.4 + v)
          ..lineTo(21, 15.4 + v),
        _z(const Color(0x401A3014), 0.5),
      );
    }
    final z = math.Random(5);
    for (var i = 0; i < 46; i++) {
      final m = leib.computeMetrics().elementAt(i % 5 == 0 ? 1 : 0), t = m.getTangentForOffset(z.nextDouble() * m.length)!, o = t.position + Offset(-t.vector.dy, t.vector.dx) * (z.nextDouble() * 6 - 3);
      for (final w in const [0.4, 2.2, 4.2]) {
        c.drawLine(o, o + Offset(math.cos(w), math.sin(w)) * 0.9, _z(const Color(0xCCF6EED0), 0.18));
      }
    }
    for (var i = 0; i < 6; i++) {
      s.koerper(gedreht(ovalPfad(const Offset(0, -1.5), 1.6, 2.6), i * math.pi / 3, const Offset(25, 2.9)), const Color(0xFFE07FA0), h: 0.2, kante: 0.1);
    }
    s
      ..koerper(kreisPfad(const Offset(25, 2.9), 0.9), const Color(0xFFF2CC5A), h: 0.1, kante: 0.1)
      ..koerper(vieleck(const [Offset(10.8, 22.4), Offset(19.2, 22.4), Offset(18, 29.2), Offset(12, 29.2)]), const Color(0xFFB4643C), h: 0.9, kante: 0.3)
      ..koerper(eckPfad(const Offset(15, 22), 9.4, 2.6, 0.6), const Color(0xFFC0714A), h: 0.4, kante: 0.25);
  }

  void _banane(Stift s) {
    final c = s.c, p = Path()
      ..moveTo(3, 1)
      ..lineTo(5.6, 1.2)
      ..cubicTo(6.4, 8, 9.6, 12, 18.4, 13.4)
      ..quadraticBezierTo(19.8, 14.8, 18.6, 16.6)
      ..cubicTo(9, 20, 1, 15.4, 1.6, 6)
      ..quadraticBezierTo(1.8, 3, 3, 1)
      ..close();
    s.koerper(p, const Color(0xFFE8C545), h: 1.2, glanz: 0.3, kante: 0.4);
    c
      ..drawPath(
        Path()
          ..moveTo(4, 4)
          ..cubicTo(4, 11, 8.6, 15, 17, 15.2),
        _z(const Color(0x73A07A1A), 0.6),
      )
      ..drawPath(Path()..moveTo(2.8, 0.8)..lineTo(5.8, 1)..lineTo(5.6, 3)..lineTo(2.6, 2.8)..close(), Paint()..color = const Color(0xFF6A5220))
      ..drawCircle(const Offset(18.4, 15), 0.9, Paint()..color = const Color(0xFF4A3818));
    for (final (x, y) in const [(4.6, 9.0), (7.4, 13.6), (12.0, 15.6), (9.6, 15.6)]) {
      c.drawOval(Rect.fromCenter(center: Offset(x, y), width: 0.9, height: 0.5), Paint()..color = const Color(0x806A4A14));
    }
  }

  void _bumerang(Stift s) {
    final c = s.c, p = Path()
      ..moveTo(1.4, 3)
      ..quadraticBezierTo(4.6, -0.6, 8.2, 3)
      ..cubicTo(9.4, 12, 13, 20, 27, 21.6)
      ..quadraticBezierTo(31, 25.2, 27, 28.6)
      ..cubicTo(14, 30, 7, 29.6, 3.6, 27)
      ..cubicTo(0, 23, 0.4, 12, 1.4, 3)
      ..close();
    maleHolz(s, p, const Color(0xFFB06A34), h: 1.1);
    s.linie(p, const Color(0xFF3A2010), 0.5);
    for (final (o, w) in const [(Offset(4.8, 6), 0.0), (Offset(5.2, 9.4), 0.05), (Offset(21, 24.8), 1.5), (Offset(24.4, 25.2), 1.5)]) {
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..rotate(w)
        ..drawPath(Path()..moveTo(-3, 1)..lineTo(0, -1)..lineTo(3, 1), _z(const Color(0xFFF2E2B8), 0.9))
        ..restore();
    }
    for (var i = 0; i < 7; i++) {
      final w = i * 0.9;
      c.drawCircle(const Offset(8, 23) + Offset(math.cos(w), math.sin(w)) * 2.6, 0.55, Paint()..color = const Color(0xFFF2E2B8));
    }
    c.drawCircle(const Offset(8, 23), 1.1, Paint()..color = const Color(0xFF2F6A7A));
  }

  /// Ein zusammengerolltes Paar: eine Kugel, oben umgestülpt, und aus dem Bündchen schaut die Spitze vom zweiten.
  void _socken(Stift s, Color f, int nr) {
    final c = s.c, dreh = const [-0.4, 0.3, -0.1, 0.55][nr % 4], ball = s.klecks(const Offset(5, 5.3), 4.2, 3.95, ecken: 9, unruhe: 0.05), hell = ton(f, 0.42);
    _stoff(s, ball, 'strick', f, h: 1, rand: 0.35, mass: 0.42);
    c
      ..save()
      ..clipPath(ball)
      ..translate(5, 5.3)
      ..rotate(dreh);
    if (nr.isOdd) {
      for (final y in const [1.2, 2.5]) {
        c.drawPath(Path()..moveTo(-5, y - 1)..quadraticBezierTo(0, y + 1.3, 5, y - 1), _z(hell.withValues(alpha: 0.85), 0.6, rund: false));
      }
    } else {
      // Die Ferse des äußeren.
      c.drawPath(ovalPfad(const Offset(-2.6, 2.4), 4, 3), Paint()..color = hell.withValues(alpha: 0.75));
    }
    c.restore();
    c
      ..save()
      ..translate(5, 5.3)
      ..rotate(dreh)
      ..drawPath(ovalPfad(const Offset(0.2, -1.35), 6.6, 4.3), Paint()..color = const Color(0x4D000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.4))
      ..drawPath(ovalPfad(const Offset(0, -1.6), 6.4, 4.1), Paint()..color = ton(f, 0.12))
      ..save()
      ..clipPath(ovalPfad(const Offset(0, -1.6), 6.4, 4.1));
    for (var i = 0; i < 26; i++) {
      final w = i * math.pi / 13, r = Offset(math.cos(w) * 3.3, math.sin(w) * 2.1);
      c.drawLine(const Offset(0, -1.6) + r * 0.5, const Offset(0, -1.6) + r, _z(ton(f, -0.3), 0.26));
    }
    c
      ..restore()
      ..drawPath(ovalPfad(const Offset(0, -1.6), 6.4, 4.1), _z(ton(f, -0.55), 0.22))
      ..drawPath(ovalPfad(const Offset(0, -1.5), 3.9, 2.2), Paint()..color = ton(f, -0.66));
    s.koerper(ovalPfad(const Offset(0.4, -1.4), 2.7, 1.5), hell, h: 0.1, kante: 0.12);
    c
      ..drawArc(const Rect.fromLTWH(-2.9, -3.5, 5.8, 3.6), 3.5, 1.2, false, _z(const Color(0x66FFFFFF), 0.4))
      ..restore();
    if (nr % 3 == 1) {
      // Ein Flicken, nicht ganz in der richtigen Farbe.
      final o = Offset(6.9, 7), fl = gedreht(eckPfad(Offset.zero, 2.1, 1.7, 0.4), -0.3, o);
      c.drawPath(fl, Paint()..color = Color.lerp(f, const Color(0xFFD9A94E), 0.6)!);
      for (var i = -1; i < 2; i++) {
        c.drawLine(o + Offset(i * 0.6 - 0.2, -0.8), o + Offset(i * 0.6 + 0.2, 0.8), _z(const Color(0x73402810), 0.18));
      }
    }
  }

  void _apfel(Stift s) {
    final c = s.c, p = Path()
      ..moveTo(5, 2.4)
      ..cubicTo(7, 0.6, 9.4, 2, 9.2, 5)
      ..cubicTo(9, 8.4, 6.8, 9.8, 5, 9)
      ..cubicTo(3.2, 9.8, 1, 8.4, 0.8, 5)
      ..cubicTo(0.6, 2, 3, 0.6, 5, 2.4)
      ..close();
    s
      ..koerper(p, const Color(0xFFC25A3A), h: 1, glanz: 0.36, kante: 0.3)
      ..hauch(const Offset(6.8, 6.6), 1.6, const Color(0x59E8C24A))
      ..strang(Path()..moveTo(5, 2.6)..quadraticBezierTo(5, 1.2, 5.8, 0.6), const Color(0xFF4A3018), 0.6, h: 0.2)
      ..koerper(
        Path()
          ..moveTo(5.4, 1.4)
          ..quadraticBezierTo(7.4, -0.4, 8.6, 1)
          ..quadraticBezierTo(7, 2.4, 5.4, 1.4)
          ..close(),
        const Color(0xFF6A9A48),
        h: 0.2,
        kante: 0.12,
      );
    c.drawPath(ovalPfad(const Offset(2.9, 4), 1.3, 2.2), Paint()..color = const Color(0xB3FFFFFF));
  }

  void _wecker(Stift s, Color f) {
    final c = s.c;
    for (final v in const [-1.0, 1.0]) {
      s
        ..metall(gedreht(ovalPfad(Offset.zero, 3.6, 2.2), v * 0.6, Offset(5 + v * 2.4, 1.6)), const Color(0xFFD0C49A), h: 0.3)
        ..strang(Path()..moveTo(5 + v * 2.4, 8.2)..lineTo(5 + v * 3.4, 9.5), const Color(0xFF3A3A40), 0.8, h: 0.3);
    }
    s
      ..koerper(kreisPfad(const Offset(5, 5.5), 3.9), f, h: 0.9, glanz: 0.36, kante: 0.3)
      ..koerper(kreisPfad(const Offset(5, 5.5), 3), const Color(0xFFF6F0DE), h: 0, kante: 0.15);
    for (var i = 0; i < 12; i++) {
      final r = Offset(math.sin(i * math.pi / 6), -math.cos(i * math.pi / 6));
      c.drawLine(const Offset(5, 5.5) + r * 2.5, const Offset(5, 5.5) + r * (i % 3 == 0 ? 2 : 2.3), _z(const Color(0xFF2A2420), 0.26));
    }
    c
      ..drawLine(const Offset(5, 5.5), const Offset(5, 3.8), _z(const Color(0xFF2A2420), 0.42))
      ..drawLine(const Offset(5, 5.5), const Offset(6.3, 6.2), _z(const Color(0xFF2A2420), 0.42));
  }

  void _ente(Stift s) {
    const gelb = Color(0xFFF0C440);
    final c = s.c;
    s
      ..koerper(
        Path()
          ..moveTo(1.2, 5.4)
          ..quadraticBezierTo(2.4, 6, 3.6, 5.4)
          ..quadraticBezierTo(8.8, 4, 9, 6.6)
          ..quadraticBezierTo(8.6, 9.3, 5, 9.3)
          ..quadraticBezierTo(1.4, 9.2, 1.2, 5.4)
          ..close(),
        gelb,
        h: 0.9,
        glanz: 0.34,
        kante: 0.25,
      )
      ..koerper(kreisPfad(const Offset(6.6, 3.4), 2.5), gelb, h: 0.6, glanz: 0.4, kante: 0.25)
      ..koerper(ovalPfad(const Offset(8.8, 3.9), 2, 1.1), const Color(0xFFE07A2C), h: 0.3, kante: 0.12)
      ..koerper(gedreht(ovalPfad(Offset.zero, 3.6, 2), 0.16, const Offset(4.4, 7)), ton(gelb, -0.1), h: 0.2, kante: 0.12);
    c
      ..drawCircle(const Offset(7.3, 2.8), 0.42, Paint()..color = const Color(0xFF1E1610))
      ..drawCircle(const Offset(7.18, 2.68), 0.14, Paint()..color = const Color(0xFFFFFFFF));
  }

  void _ball(Stift s, Color f) {
    final c = s.c, p = kreisPfad(const Offset(5, 5), 4.2);
    s.koerper(p, f, h: 1, glanz: 0.36, kante: 0.25);
    c
      ..save()
      ..clipPath(p)
      ..drawPath(
        Path()
          ..moveTo(0, 4)
          ..quadraticBezierTo(5, 6.6, 10, 3.6),
        _z(const Color(0xFFF4ECD8), 1.5),
      )
      ..restore()
      ..drawPath(ovalPfad(const Offset(3.6, 3), 1.6, 1.1), Paint()..color = const Color(0x8CFFFFFF));
  }

  /// Ein Anhänger mit einem Namen, für den Griff.
  static void anhaenger(Canvas c, Offset o, String name) {
    if (name.isEmpty) return;
    final s = Stift(c, 4), b = math.max(9.0, name.length * 1.7 + 4);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(0.12);
    s
      ..strang(Path()..moveTo(-b / 2 + 1, 0)..quadraticBezierTo(-b / 2 - 3, -1.6, -b / 2 - 4, -5), const Color(0xFFB9A27A), 0.4)
      ..papier(
        Path()
          ..moveTo(-b / 2 - 1, 0)
          ..lineTo(-b / 2 + 1.4, -2.6)
          ..lineTo(b / 2, -2.6)
          ..lineTo(b / 2, 2.6)
          ..lineTo(-b / 2 + 1.4, 2.6)
          ..close(),
        const Color(0xFFF1E6C8),
        h: 0.6,
        fasern: 8,
      )
      ..kreis(Offset(-b / 2 + 1, 0), 0.5, const Color(0xFF6A5430));
    maleText(c, name, const Offset(0.8, 0), 2.6, const Color(0xFF2E3850), schrift: MSchriftFamilie.papierHand);
    c.restore();
  }

  static ui.Image bild(Packdinge d, String was, (int, int) mass, double k, {int? farbe, int nr = 0}) => rastere(Size(mass.$1 * 10 + 4, mass.$2 * 10 + 4) * k, (c) {
    c
      ..scale(k)
      ..translate(1.4, 1.2);
    d.male(c, was, farbe: farbe, nr: nr);
  });
}
