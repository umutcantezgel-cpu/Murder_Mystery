import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../sprechstunde_spiel.dart';
import 'stift.dart';

/// Alles, was man bei einer Sprechstunde hören oder sehen kann.
const befundarten = <Sprechort, List<String>>{
  Sprechort.herz: ['ok', 'leise', 'stolpert', 'galoppiert', 'walzer', 'huepft'],
  Sprechort.lunge: ['ok', 'pfeift', 'regen', 'frosch'],
  Sprechort.bauch: ['ok', 'knurrt', 'rennen', 'wecker', 'falter'],
  Sprechort.stirn: ['ok', 'gewitter'],
  Sprechort.augen: ['ok', 'muede', 'traenen', 'weit'],
  Sprechort.ohr: ['rund', 'klein', 'spitz', 'kerbe', 'lang', 'perle'],
  Sprechort.hand: ['ok', 'butter', 'tinte', 'erde', 'mehl', 'faden'],
};

const _tinte = Color(0xFF3A3040), _papier = Color(0xFFF6EBD3), _rosa = Color(0xFFDB8292), _blau = Color(0xFF9CC3D2);

Paint _z(Color f, double b) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round
  ..strokeWidth = b
  ..color = f;

Paint _f(Color f) => Paint()..color = f;

/// Malt den Befund [art] an [ort] in einen Kreis um [mitte]. [t] läuft, seit man horcht, [haut] ist die Hautfarbe des Patienten.
void maleBefund(Canvas c, Offset mitte, double r, Sprechort ort, String art, double t, {Color haut = const Color(0xFFE6BD9C), Color haar = const Color(0xFF6B5442)}) {
  final rand = Path()..addOval(Rect.fromCircle(center: mitte, radius: r));
  c
    ..save()
    ..clipPath(rand)
    ..translate(mitte.dx, mitte.dy)
    ..scale(r / 10);
  final feld = Rect.fromCircle(center: Offset.zero, radius: 10.4);
  if (ort.horcht) {
    c.drawRect(feld, Paint()..shader = ui.Gradient.radial(const Offset(-2, -3), 14, [const Color(0xFFFFF7E4), _papier, ton(_papier, -0.16)], const [0, 0.6, 1]));
  } else {
    c.drawRect(feld, Paint()..shader = ui.Gradient.radial(const Offset(-3, -4), 16, [ton(haut, 0.14), haut, ton(haut, -0.2)], const [0, 0.5, 1]));
  }
  switch (ort) {
    case Sprechort.herz:
      _herz(c, art, t);
    case Sprechort.lunge:
      _lunge(c, art, t);
    case Sprechort.bauch:
      _bauch(c, art, t);
    case Sprechort.stirn:
      _stirn(c, art, t, haut, haar);
    case Sprechort.augen:
      _augen(c, art, t, haut, haar);
    case Sprechort.ohr:
      _ohr(c, art, haut, haar);
    case Sprechort.hand:
      _hand(c, art, t, haut);
  }
  c.restore();
}

/// Wie stark das Herz nach [t] Sekunden gerade ausschlägt.
double herzschlag(String art, double t) {
  final (schlaege, dauer) = herztakte[art] ?? herztakte['ok']!;
  final x = t % dauer;
  var s = 0.0;
  for (final (ab, a) in schlaege) {
    for (final d in [x - ab, x - ab + dauer]) {
      if (d >= 0) s = math.max(s, a * math.exp(-d * 9) * math.min(1, d * 40));
    }
  }
  return s;
}

void _herz(Canvas c, String art, double t) {
  final s = herzschlag(art, t), k = 0.86 + 0.26 * s;
  c
    ..save()
    ..translate(art == 'walzer' ? math.sin(t * 2.5) * 0.9 : 0, -1.9 - (art == 'huepft' ? 1.6 * s : 0))
    ..rotate(art == 'walzer' ? math.sin(t * 2.5) * 0.16 : (art == 'stolpert' ? 0.12 : 0))
    ..scale(k);
  final h = Path()
    ..moveTo(0, 5.4)
    ..cubicTo(-7.6, 0.6, -6.4, -5.2, -3, -5.2)
    ..cubicTo(-1.2, -5.2, -0.2, -3.8, 0, -2.8)
    ..cubicTo(0.2, -3.8, 1.2, -5.2, 3, -5.2)
    ..cubicTo(6.4, -5.2, 7.6, 0.6, 0, 5.4)
    ..close();
  c
    ..drawPath(h, Paint()..shader = ui.Gradient.radial(const Offset(-2, -2.6), 9, [ton(_rosa, 0.34), _rosa, ton(_rosa, -0.18)], const [0, 0.5, 1]))
    ..drawPath(h, _z(_tinte, 0.45))
    ..drawPath(Path()..moveTo(-4.4, -1.2)..quadraticBezierTo(-4.4, -3.6, -2.8, -3.8), _z(const Color(0xB0FFFFFF), 0.7));
  // Ein Pflaster für eines, das stolpert, und Schuhe für eines, das tanzt.
  if (art == 'stolpert') {
    for (final w in const [-0.6, 0.9]) {
      c
        ..save()
        ..translate(1.9, -0.8)
        ..rotate(w)
        ..drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: 4.2, height: 1.5), const Radius.circular(0.7)), _f(const Color(0xFFF2D6A8)))
        ..drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: 4.2, height: 1.5), const Radius.circular(0.7)), _z(const Color(0xFFB58A54), 0.2))
        ..restore();
    }
  }
  if (art == 'walzer') {
    for (final x in const [-1.4, 1.4]) {
      final y = 5.6 + (math.sin(t * 5 + x) > 0 ? 0.5 : 0);
      c
        ..drawLine(Offset(x * 0.8, 3.9), Offset(x, y), _z(_tinte, 0.4))
        ..drawOval(Rect.fromCenter(center: Offset(x * 1.4, y + 0.2), width: 2.2, height: 0.9), _f(_tinte));
    }
  }
  c.restore();
  // Der Papierstreifen darunter zeichnet mit, damit auch sieht, wer nichts hört.
  final linie = Path();
  for (var i = 0; i <= 60; i++) {
    final x = -9.0 + i * 0.3, z = t - (60 - i) * 0.045, a = z < 0 ? 0.0 : herzschlag(art, z), y = 6.9 - 4.6 * a * (i % 3 == 1 ? -0.35 : 1);
    i == 0 ? linie.moveTo(x, y) : linie.lineTo(x, y);
  }
  c.drawPath(linie, _z(const Color(0xFF3E6E74), 0.4));
}

Path _fluegel(double s, double k) => Path()
  ..moveTo(s * 0.9, -4.6)
  ..cubicTo(s * 3.6 * k, -6.4, s * 6.8 * k, -1.2, s * 6.6 * k, 3.6)
  ..cubicTo(s * 6.4 * k, 6.4, s * 3.6 * k, 5.2, s * 1.4, 3.4)
  ..cubicTo(s * 0.9, 1.4, s * 1.0, -2, s * 0.9, -4.6)
  ..close();

void _lunge(Canvas c, String art, double t) {
  final atem = 0.5 - 0.5 * math.cos(t * math.pi / 1.05), k = 0.9 + 0.2 * atem, ruck = art == 'regen' && t % 2.1 > 1.5 ? math.sin(t * 46) * 0.25 : 0.0;
  c
    ..save()
    ..translate(ruck, 0.6)
    ..drawLine(const Offset(0, -9), const Offset(0, -3.4), _z(_tinte, 1.5))
    ..drawLine(const Offset(0, -9), const Offset(0, -3.4), _z(const Color(0xFFEAF2F2), 0.8));
  for (final s in const [-1.0, 1.0]) {
    final p = _fluegel(s, k);
    c
      ..drawPath(p, Paint()..shader = ui.Gradient.linear(const Offset(0, -6), const Offset(0, 6), [ton(_blau, 0.26), _blau]))
      ..drawPath(p, _z(_tinte, 0.42));
    if (art != 'frosch' || s < 0) {
      final z = _z(const Color(0x8056808E), 0.35);
      c
        ..drawPath(Path()..moveTo(s * 1.2, -2.4)..quadraticBezierTo(s * 3, -1.4, s * 4.4 * k, 1.6), z)
        ..drawPath(Path()..moveTo(s * 2.2, -1.8)..quadraticBezierTo(s * 2.6, 1, s * 2.8 * k, 3.4), z);
    }
  }
  switch (art) {
    case 'pfeift':
      // Beim Ausatmen kommen zwei Noten heraus, die sich nicht leiden können.
      for (final (i, x) in const [-5.6, 5.2].indexed) {
        final u = ((t / 2.1 + 0.42 + 0.14 * i) % 1.0), y = -3 - 6 * u, a = (math.sin(u * math.pi) * 1.4).clamp(0.0, 1.0);
        final p = _z(_tinte.withValues(alpha: a), 0.45), o = Offset(x + math.sin(u * 9 + i) * 0.8, y);
        c
          ..drawOval(Rect.fromCenter(center: o, width: 1.9, height: 1.4), _f(_tinte.withValues(alpha: a)))
          ..drawLine(o + const Offset(0.8, -0.1), o + const Offset(0.8, -3.4), p)
          ..drawLine(o + const Offset(0.8, -3.4), o + const Offset(2.2, -2.6), p);
      }
    case 'regen':
      c.drawPath(
        Path()
          ..addOval(Rect.fromCircle(center: const Offset(-1.8, -1.2), radius: 1.7))
          ..addOval(Rect.fromCircle(center: const Offset(0.4, -1.9), radius: 2.1))
          ..addOval(Rect.fromCircle(center: const Offset(2.3, -1), radius: 1.5))
          ..addRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-3.2, -1.2, 3.6, 0.5), const Radius.circular(0.8))),
        _f(const Color(0xFF6E7F96)),
      );
      for (var i = 0; i < 6; i++) {
        final u = (t * 1.3 + i * 0.37) % 1.0, x = -2.6 + i * 1.05;
        c.drawLine(Offset(x, 1 + 4 * u), Offset(x - 0.25, 1.9 + 4 * u), _z(const Color(0xFF3F78A8).withValues(alpha: 1 - u * 0.7), 0.42));
      }
    case 'frosch':
      final b = 0.5 + 0.5 * math.sin(t * 5);
      c
        ..save()
        ..translate(3.7, 1.5);
      const gruen = Color(0xFF86A94E);
      c
        ..drawOval(Rect.fromCenter(center: const Offset(0, 0.7), width: 5, height: 3.2), _f(gruen))
        ..drawOval(Rect.fromCenter(center: const Offset(0, 0.7), width: 5, height: 3.2), _z(_tinte, 0.3))
        ..drawOval(Rect.fromCenter(center: Offset(0, 1.7 + 0.3 * b), width: 2 + 1.6 * b, height: 1.2 + 1.3 * b), _f(ton(gruen, 0.4)));
      for (final x in const [-1.5, 1.5]) {
        c
          ..drawCircle(Offset(x, -0.9), 0.95, _f(gruen))
          ..drawCircle(Offset(x, -0.9), 0.95, _z(_tinte, 0.25))
          ..drawCircle(Offset(x, -0.9), 0.42, _f(_tinte));
      }
      c
        ..drawPath(Path()..moveTo(-1.7, 0.6)..quadraticBezierTo(0, 1.5, 1.7, 0.6), _z(_tinte, 0.3))
        ..restore();
  }
  c.restore();
}

void _bauch(Canvas c, String art, double t) {
  final w = art == 'ok' ? 0.12 : 0.3, atem = math.sin(t * 2.2) * w;
  final r = Rect.fromCenter(center: const Offset(0, 0.4), width: 15 + atem, height: 14.4 - atem);
  c
    ..drawOval(r, Paint()..shader = ui.Gradient.radial(const Offset(-2, -3), 11, const [Color(0xFFFFF3DC), Color(0xFFF3D3AE)]))
    ..drawOval(r, _z(_tinte, 0.42));
  switch (art) {
    case 'knurrt':
      final a = 0.4 + 0.6 * math.sin(t * 6).abs();
      for (var i = 0; i < 3; i++) {
        final q = Path(), y = -2.6 + 2.8 * i;
        for (var k = 0; k <= 8; k++) {
          final x = -4.4 + 1.1 * k, yy = y + (k.isEven ? -0.7 : 0.7) * a * (i == 1 ? 1.4 : 1);
          k == 0 ? q.moveTo(x, yy) : q.lineTo(x, yy);
        }
        c.drawPath(q, _z(const Color(0xFFB0643A), 0.55));
      }
    case 'rennen':
      // Zwei kleine Pferde, immer im Kreis. Seines ist das hintere.
      c.drawOval(Rect.fromCenter(center: const Offset(0, 0.9), width: 12, height: 8.4), _z(const Color(0xFFC9A876), 2.2));
      for (final (i, f) in const [Color(0xFF7A5238), Color(0xFF3F5E7A)].indexed) {
        final u = t * 2.4 - i * 0.9, o = Offset(math.cos(u) * 5.7, 0.9 + math.sin(u) * 3.9), rechts = math.sin(u) < 0;
        c
          ..save()
          ..translate(o.dx, o.dy - 1 - 0.5 * math.sin(t * 16 + i).abs())
          ..scale(rechts ? 0.52 : -0.52, 0.52);
        _pferd(c, f, t + i);
        c.restore();
      }
    case 'wecker':
      final an = t % 1.6 > 1.0, z = an ? math.sin(t * 60) * 0.12 : 0.0;
      c
        ..save()
        ..translate(z * 2, 0.8)
        ..rotate(z);
      for (final s in const [-1.0, 1.0]) {
        c
          ..drawLine(Offset(s * 2.2, 3), Offset(s * 3.1, 4.4), _z(_tinte, 0.7))
          ..save()
          ..translate(s * 2.4, -3.8)
          ..rotate(s * 0.6)
          ..drawArc(Rect.fromCenter(center: Offset.zero, width: 3.2, height: 3), math.pi, math.pi, true, _f(const Color(0xFFD0A24A)))
          ..drawArc(Rect.fromCenter(center: Offset.zero, width: 3.2, height: 3), math.pi, math.pi, true, _z(_tinte, 0.3))
          ..restore();
      }
      c
        ..drawCircle(Offset.zero, 4, _f(const Color(0xFFD0A24A)))
        ..drawCircle(Offset.zero, 3.2, _f(const Color(0xFFFFFBF0)))
        ..drawCircle(Offset.zero, 4, _z(_tinte, 0.35))
        ..drawLine(Offset.zero, Offset(math.sin(t * 0.8) * 1.5, -math.cos(t * 0.8) * 1.5), _z(_tinte, 0.55))
        ..drawLine(Offset.zero, Offset(math.sin(t * 6.3) * 2.5, -math.cos(t * 6.3) * 2.5), _z(_tinte, 0.35))
        ..restore();
    case 'falter':
      for (var i = 0; i < 4; i++) {
        final u = t * (0.9 + 0.13 * i) + i * 1.7, o = Offset(math.sin(u * 1.3) * 4.4, 0.6 + math.cos(u * 1.7) * 3.6), auf = 0.35 + 0.65 * math.sin(t * 11 + i).abs(), f = const [Color(0xFFE2A13C), Color(0xFF6FA3C4), Color(0xFFD98BA0), Color(0xFF9BB45C)][i];
        c
          ..save()
          ..translate(o.dx, o.dy)
          ..rotate(math.sin(u) * 0.5);
        for (final s in const [-1.0, 1.0]) {
          c
            ..drawOval(Rect.fromCenter(center: Offset(s * 0.95 * auf, -0.5), width: 1.8 * auf, height: 1.9), _f(f))
            ..drawOval(Rect.fromCenter(center: Offset(s * 0.75 * auf, 0.8), width: 1.3 * auf, height: 1.3), _f(ton(f, 0.2)));
        }
        c
          ..drawLine(const Offset(0, -1), const Offset(0, 1.2), _z(_tinte, 0.35))
          ..restore();
      }
    default:
      // Ein Bauch, dem nichts fehlt, schläft.
      for (final x in const [-2.6, 2.6]) {
        c.drawArc(Rect.fromCenter(center: Offset(x, -0.8), width: 2.4, height: 1.6), 0.2, math.pi - 0.4, false, _z(_tinte, 0.45));
      }
      c.drawArc(Rect.fromCenter(center: Offset(0, 1.6 + atem), width: 4.4, height: 2.8), 0.3, math.pi - 0.6, false, _z(_tinte, 0.45));
  }
}

void _pferd(Canvas c, Color f, double t) {
  final lauf = math.sin(t * 16) * 0.8;
  for (final (x, s) in const [(-2.2, 1.0), (-1.6, -1.0), (1.6, -1.0), (2.2, 1.0)]) {
    c.drawLine(Offset(x, 0.6), Offset(x + s * lauf * 1.4, 3), _z(ton(f, -0.15), 0.7));
  }
  c
    ..drawOval(Rect.fromCenter(center: Offset.zero, width: 6.2, height: 2.9), _f(f))
    ..drawPath(Path()..moveTo(1.6, -0.6)..lineTo(3.4, -4)..lineTo(5.8, -2.7)..lineTo(5.5, -1.8)..lineTo(4, -2)..lineTo(2.9, 0.8)..close(), _f(f))
    ..drawPath(Path()..moveTo(-2.9, -0.6)..quadraticBezierTo(-5.2, -1 + lauf, -5.4, 1.4), _z(ton(f, -0.35), 0.8))
    ..drawPath(Path()..moveTo(1.4, -1)..quadraticBezierTo(1.8, -3, 3.2, -4.2), _z(ton(f, -0.35), 0.9));
}

void _braue(Canvas c, double s, double y, double innen, Color haar) => c.drawPath(
  Path()
    ..moveTo(s * 1.9, y + innen)
    ..quadraticBezierTo(s * 4.6, y - 1.5, s * 7.6, y + 0.5),
  _z(ton(haar, -0.1), 1.15),
);

void _stirn(Canvas c, String art, double t, Color haut, Color haar) {
  final weh = art == 'gewitter';
  c.drawPath(Path()..moveTo(-11, -11)..lineTo(11, -11)..lineTo(11, -5.6)..quadraticBezierTo(5, -8.6, 0.6, -6.2)..quadraticBezierTo(-4.5, -8.8, -11, -5)..close(), Paint()..shader = ui.Gradient.linear(const Offset(0, -10), const Offset(0, -5), [ton(haar, 0.1), ton(haar, -0.16)]));
  final falte = _z(ton(haut, -0.34).withValues(alpha: weh ? 0.75 : 0.25), 0.42);
  for (var i = 0; i < 3; i++) {
    final y = -3.7 + 1.7 * i;
    c.drawPath(Path()..moveTo(-5.4 + i * 0.5, y + (weh ? 0.8 : 0.1))..quadraticBezierTo(0, y - (weh ? 1.4 : 0.5), 5.4 - i * 0.5, y + (weh ? 0.8 : 0.1)), falte);
  }
  for (final s in const [-1.0, 1.0]) {
    _braue(c, s, weh ? 3.6 : 3.1, weh ? 1.2 : 0.2, haar);
    if (weh) c.drawPath(Path()..moveTo(s * 0.9, 1.6)..quadraticBezierTo(s * 0.5, 3, s * 0.9, 4.6), _z(ton(haut, -0.4), 0.45));
    c.drawArc(Rect.fromCenter(center: Offset(s * 4.7, 7.2), width: 5.2, height: weh ? 1.4 : 3.2), weh ? 0.1 : math.pi, math.pi - (weh ? 0.2 : 0), false, _z(ton(haut, -0.55), 0.55));
  }
  if (!weh) return;
  // Dahinter braut sich etwas zusammen.
  final o = Offset(math.sin(t * 0.8) * 0.8, -2.2), blitz = t % 1.7 < 0.16;
  c
    ..save()
    ..translate(o.dx, o.dy);
  final wolke = Path()
    ..addOval(Rect.fromCircle(center: const Offset(-2, 0), radius: 1.7))
    ..addOval(Rect.fromCircle(center: const Offset(0.1, -0.9), radius: 2.2))
    ..addOval(Rect.fromCircle(center: const Offset(2.2, 0.1), radius: 1.6))
    ..addRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-3.4, 0, 3.5, 1.7), const Radius.circular(0.8)));
  c
    ..drawPath(wolke, _f(Color.lerp(const Color(0xCC5A6078), const Color(0xEEB9BCCF), blitz ? 1 : 0)!))
    ..drawPath(Path()..moveTo(0.6, 1.4)..lineTo(-0.7, 3.4)..lineTo(0.3, 3.4)..lineTo(-0.5, 5.4)..lineTo(1.7, 2.7)..lineTo(0.7, 2.7)..lineTo(1.6, 1.4)..close(), _f(const Color(0xFFF2C14E).withValues(alpha: blitz ? 1 : 0.7)))
    ..restore();
}

void _augen(Canvas c, String art, double t, Color haut, Color haar) {
  final blinzelt = t % 2.6 > 2.45, offen = blinzelt ? 0.12 : (art == 'muede' ? 0.46 + 0.1 * math.sin(t * 1.4) : (art == 'weit' ? 1.3 : (art == 'traenen' ? 0.66 : 0.9)));
  for (final s in const [-1.0, 1.0]) {
    final m = Offset(s * 4.6, 0.4), weit = 3.3, hoch = 2.7 * offen;
    _braue(c, s, art == 'weit' ? -6.4 : -4.2, art == 'traenen' || art == 'muede' ? -0.7 : 0.2, haar);
    if (art == 'muede') {
      for (var i = 0; i < 3; i++) {
        c.drawArc(Rect.fromCenter(center: m + Offset(0, 1.2 + 0.9 * i), width: 6.4 - i * 0.7, height: 3.4), 0.35, math.pi - 0.7, false, _z(const Color(0xFF7A6690).withValues(alpha: 0.62 - 0.13 * i), 0.7));
      }
    }
    final auge = Path()
      ..moveTo(m.dx - weit, m.dy)
      ..quadraticBezierTo(m.dx, m.dy - hoch * 1.7, m.dx + weit, m.dy)
      ..quadraticBezierTo(m.dx, m.dy + hoch * 1.5, m.dx - weit, m.dy)
      ..close();
    c
      ..drawPath(auge, _f(const Color(0xFFFDFAF2)))
      ..save()
      ..clipPath(auge)
      ..drawCircle(m + Offset(math.sin(t * 0.9) * 0.6, 0), 1.75, _f(const Color(0xFF5E7A6A)))
      ..drawCircle(m + Offset(math.sin(t * 0.9) * 0.6, 0), 0.85, _f(const Color(0xFF241E28)))
      ..drawCircle(m + Offset(math.sin(t * 0.9) * 0.6 - 0.6, -0.6), 0.42, _f(const Color(0xFFFFFFFF)));
    if (art == 'traenen') c.drawRect(Rect.fromLTRB(m.dx - weit, m.dy + 0.9, m.dx + weit, m.dy + 4), _f(const Color(0x9988C6E8)));
    c
      ..restore()
      ..drawPath(Path()..moveTo(m.dx - weit, m.dy)..quadraticBezierTo(m.dx, m.dy - hoch * 1.7, m.dx + weit, m.dy), _z(ton(haut, -0.6), 0.62));
    if (art == 'traenen') {
      final u = (t * 0.6 + (s > 0 ? 0.4 : 0)) % 1.0, o = m + Offset(s * 1.6, 2.2 + 5.5 * u);
      c.drawPath(Path()..moveTo(o.dx, o.dy - 1.4)..quadraticBezierTo(o.dx + 1.3, o.dy + 0.4, o.dx, o.dy + 1)..quadraticBezierTo(o.dx - 1.3, o.dy + 0.4, o.dx, o.dy - 1.4), _f(const Color(0xFF7FBDE4).withValues(alpha: 1 - 0.6 * u)));
    }
  }
}

void _ohr(Canvas c, String art, Color haut, Color haar) {
  final (b, h, oben, laeppchen) = switch (art) {
    'klein' || 'perle' => (3.9, 5.2, 0.0, 1.0),
    'spitz' => (4.3, 6.6, 2.4, 0.8),
    'kerbe' => (6.0, 7.2, 0.0, 1.5),
    'lang' => (4.4, 6.6, 0.0, 3.4),
    _ => (5.2, 5.8, 0.0, 1.2),
  };
  // Haare und Wange links, das Ohr steht nach rechts ab.
  c.drawPath(Path()..moveTo(-11, -11)..lineTo(1.6, -11)..quadraticBezierTo(-1.2, -7.6, -2.2, -2)..quadraticBezierTo(-4, -3, -11, -2)..close(), Paint()..shader = ui.Gradient.linear(const Offset(-8, -10), const Offset(0, -3), [ton(haar, 0.12), ton(haar, -0.2)]));
  final o = Path()
    ..moveTo(-2.6, -2.6)
    ..cubicTo(-2.2, -h - 0.6, b * 0.5, -h - 1.4 - oben, b, -h * 0.62 - oben * 1.2);
  if (art == 'kerbe') {
    // Die Kerbe sitzt ganz oben am Rand, wie abgebissen.
    o
      ..lineTo(b * 0.78, -h * 0.5)
      ..lineTo(b * 1.12, -h * 0.4);
  }
  o
    ..cubicTo(b * 1.22, -h * 0.1, b * 0.9, h * 0.34, b * 0.34, h * 0.62)
    ..cubicTo(b * 0.12, h * 0.8 + laeppchen, -1.8, h * 0.74 + laeppchen, -2.4, h * 0.4)
    ..close();
  c
    ..drawPath(o.shift(const Offset(0.5, 0.6)), _f(ton(haut, -0.42).withValues(alpha: 0.5)))
    ..drawPath(o, Paint()..shader = ui.Gradient.radial(Offset(b * 0.3, -h * 0.5), h * 1.7, [ton(haut, 0.22), ton(haut, 0.02), ton(haut, -0.2)], const [0, 0.55, 1]))
    ..drawPath(o, _z(ton(haut, -0.52), 0.5));
  final innen = _z(ton(haut, -0.38), 0.75);
  c
    ..drawPath(Path()..moveTo(-1.2, -h * 0.52)..cubicTo(0.2, -h * 0.98, b * 0.72, -h * 0.9 - oben * 0.4, b * 0.72, -h * 0.26)..cubicTo(b * 0.7, h * 0.12, b * 0.36, h * 0.3, b * 0.16, h * 0.46), innen)
    ..drawPath(Path()..moveTo(-0.6, -h * 0.18)..cubicTo(b * 0.34, -h * 0.44, b * 0.44, h * 0.02, 0.2, h * 0.24), innen)
    ..drawOval(Rect.fromCenter(center: Offset(-0.7, h * 0.06), width: 1.5, height: 2.5), _f(ton(haut, -0.58)));
  if (art == 'perle') {
    final p = Offset(-0.5, h * 0.78 + laeppchen);
    c
      ..drawCircle(p + const Offset(0.2, 0.3), 1.5, _f(const Color(0x55301C10)))
      ..drawCircle(p, 1.5, Paint()..shader = ui.Gradient.radial(p - const Offset(0.5, 0.5), 2.2, const [Color(0xFFFFFFFF), Color(0xFFEDE4DA), Color(0xFFB9AAA6)], const [0, 0.5, 1]));
  }
}

void _hand(Canvas c, String art, double t, Color haut) {
  // Hinter der Hand ist es dunkel, damit man sie sieht.
  c.drawRect(Rect.fromCircle(center: Offset.zero, radius: 10.4), Paint()..shader = ui.Gradient.radial(const Offset(-2, -3), 14, const [Color(0xFF5E7470), Color(0xFF2C3B3C)]));
  final rand = _z(ton(haut, -0.55), 0.45);
  c
    ..save()
    ..rotate(math.sin(t * 1.6) * 0.04);
  for (var i = 3; i >= 0; i--) {
    final r = RRect.fromRectAndRadius(Rect.fromLTWH(-1.6, -0.6 + 2.35 * i, 8.6 - 0.5 * i, 2.7), const Radius.circular(1.35));
    c
      ..drawRRect(r, Paint()..shader = ui.Gradient.linear(Offset(0, r.top), Offset(0, r.bottom), [ton(haut, 0.12), ton(haut, -0.16)]))
      ..drawRRect(r, rand);
  }
  final daumen = Path()
    ..moveTo(-5.6, 10)
    ..cubicTo(-6.6, 3, -6.2, 0, -4.6, -2.6)
    ..cubicTo(-4.2, -5, -4.2, -8.4, -1.4, -8.6)
    ..cubicTo(1.4, -8.6, 1.4, -5, 1, -2.4)
    ..cubicTo(1.4, 1, 1.8, 2.4, 0.6, 4.6)
    ..cubicTo(-0.4, 6.6, -1, 8, -1, 10)
    ..close();
  c
    ..drawPath(daumen, Paint()..shader = ui.Gradient.linear(const Offset(-5, 0), const Offset(2, 0), [ton(haut, 0.16), haut, ton(haut, -0.14)], const [0, 0.5, 1]))
    ..drawPath(daumen, rand)
    ..drawRRect(RRect.fromRectAndCorners(const Rect.fromLTRB(-2.9, -8, 0.3, -4.8), topLeft: const Radius.circular(1.5), topRight: const Radius.circular(1.5), bottomLeft: const Radius.circular(0.7), bottomRight: const Radius.circular(0.7)), _f(ton(haut, 0.42)));
  switch (art) {
    case 'butter':
      const p = Offset(-1.6, -1.4);
      c
        ..drawOval(Rect.fromCenter(center: p, width: 4, height: 3.2), _f(const Color(0xFFE79A86)))
        ..drawOval(Rect.fromCenter(center: p, width: 2.6, height: 2), _f(const Color(0xFFF7D9C6)))
        // Darauf ein Stück Butter, das langsam nachgibt.
        ..drawPath(Path()..moveTo(-4, -1.8)..quadraticBezierTo(-1.4, -4, 1, -2)..quadraticBezierTo(1.2, 0.4, -0.2, 0.6 + 0.4 * math.sin(t))..quadraticBezierTo(-1.4, 2.6 + 0.3 * math.sin(t), -2.4, 0.4)..quadraticBezierTo(-4.2, 0.2, -4, -1.8)..close(), _f(const Color(0xD9FFE07A)))
        ..drawOval(Rect.fromCenter(center: const Offset(-2.3, -2.1), width: 1.7, height: 0.7), _f(const Color(0xDDFFFFFF)));
    case 'tinte':
      for (final (x, y, r) in const [(-1.4, -3.4, 1.5), (-2.8, -1.6, 0.8), (0.1, -1.2, 0.55), (4.6, 0.9, 1.1), (5.6, 3.2, 0.6)]) {
        c.drawOval(Rect.fromCenter(center: Offset(x, y), width: r * 2.2, height: r * 1.7), _f(const Color(0xE62B3E7A)));
      }
    case 'erde':
      c.drawPath(Path()..moveTo(-2.9, -7)..quadraticBezierTo(-1.4, -8.9, 0.3, -7)..lineTo(0.2, -6.4)..quadraticBezierTo(-1.4, -8, -2.8, -6.4)..close(), _f(const Color(0xFF4A3524)));
      for (final (x, y, r) in const [(-3.4, 0.4, 0.9), (-1.4, 2.6, 0.7), (-2.6, -3.2, 0.5), (3.6, 0.8, 0.8), (5.4, 3.4, 0.6), (2.6, 5.2, 0.7), (0.0, -1.4, 0.4)]) {
        c.drawOval(Rect.fromCenter(center: Offset(x, y), width: r * 2.4, height: r * 1.4), _f(const Color(0xB0553C28)));
      }
    case 'mehl':
      for (final (x, y, r) in const [(-2.0, -3.0, 1.6), (-3.2, 1.4, 1.3), (-0.8, 3.0, 1.1), (4.0, 0.9, 1.5), (5.0, 3.4, 1.1), (3.0, 5.6, 1.2)]) {
        c.drawOval(Rect.fromCenter(center: Offset(x, y), width: r * 2.4, height: r * 1.7), _f(const Color(0xC8FFFDF6)));
      }
      for (var i = 0; i < 7; i++) {
        final u = (t * 0.4 + i * 0.21) % 1.0;
        c.drawCircle(Offset(-6 + 2.1 * i, 2 + 7 * u), 0.28, _f(const Color(0xFFFFFFFF).withValues(alpha: 1 - u)));
      }
    case 'faden':
      const rot = Color(0xFFD9793E);
      for (final y in const [-2.8, -2.1]) {
        c.drawPath(Path()..moveTo(-4.7, y)..quadraticBezierTo(-1.8, y + 1.1, 1.2, y), _z(rot, 0.6));
      }
      for (final s in const [-1.0, 1.0]) {
        c.drawPath(Path()..moveTo(-1.7, -1.9)..cubicTo(-1.7 + s * 3.2, -4.6, -1.7 + s * 4, -1, -1.7, -1.9), _z(rot, 0.55));
        c.drawPath(Path()..moveTo(-1.7, -1.9)..quadraticBezierTo(-1.7 + s * 0.6, 0.4, -1.7 + s * 1.6, 1.6), _z(rot, 0.5));
      }
  }
  c.restore();
}
