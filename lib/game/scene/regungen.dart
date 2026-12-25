import 'dart:math' as math;
import 'dart:ui';

import 'palette.dart';

/// Wie die Welt antwortet, wenn man etwas anfasst.
enum Regungsart {
  blaetter(1.9),
  schnee(1.6),
  bluetenblaetter(1.9),
  tropfen(1.5),
  spritzer(0.9),
  noten(1.7),
  funken(1.4),
  staub(1.1),
  schall(0.9),
  papier(1.8),
  bienen(3.2),
  falter(3.4),
  glitzer(1.3),
  kruemel(0.9),
  licht(0.8);

  const Regungsart(this.dauer);

  /// So lange ist sie zu sehen, in Sekunden.
  final double dauer;
}

/// Malt Blätter, Tropfen, Noten und alles andere, was nach einer Berührung kurz durch die Luft fliegt.
abstract final class RegungsMaler {
  /// Feld um den Fußpunkt [o]; [hoch] ist die Höhe des Dings in Bildpunkten.
  static Rect feld(Offset o, double hoch) => Rect.fromLTRB(o.dx - 64, o.dy - hoch - 60, o.dx + 64, o.dy + 26);

  /// [t] Sekunden nach der Berührung. [seed] macht jede ein wenig anders.
  static void male(Canvas c, Offset o, double hoch, Regungsart art, double t, int seed) {
    if (t < 0 || t >= art.dauer) return;
    final w = math.Random(seed), f = t / art.dauer;
    c.save();
    c.translate(o.dx, o.dy);
    switch (art) {
      case Regungsart.blaetter:
        _fallend(c, w, hoch, t, 14, const [Color(0xFF6FA24A), Color(0xFF8DB85A), Color(0xFF4E7F3C), Color(0xFFC9A24A)], _blatt);
      case Regungsart.bluetenblaetter:
        _fallend(c, w, hoch + 6, t, 12, const [Color(0xFFF4B6C6), Color(0xFFFBE3E8), Color(0xFFE88AA4), Color(0xFFFFF4D8)], _bluete);
      case Regungsart.papier:
        _fallend(c, w, hoch + 22, t, 6, const [Color(0xFFF6EFDD), Color(0xFFE9DFC4), Color(0xFFFFFFFF)], _bogen);
      case Regungsart.schnee:
        _fallend(c, w, hoch, t, 20, const [Color(0xFFFFFFFF), Color(0xFFE6F0FA)], _flocke);
        _wolke(c, w, hoch * 0.7, f, const Color(0xFFF4F8FC), 0.5);
      case Regungsart.staub:
        _wolke(c, w, hoch * 0.6, f, const Color(0xFFD9CDB8), 0.55);
      case Regungsart.tropfen:
        _tropfen(c, w, hoch, t);
      case Regungsart.spritzer:
        _spritzer(c, w, hoch, t, f);
      case Regungsart.kruemel:
        _brocken(c, w, hoch, t);
      case Regungsart.noten:
        _noten(c, w, hoch, t);
      case Regungsart.funken:
        _funken(c, w, hoch, t);
      case Regungsart.schall:
        _schall(c, hoch, t);
      case Regungsart.bienen:
        _bienen(c, w, hoch, t, f);
      case Regungsart.falter:
        _falter(c, w, hoch, t, f);
      case Regungsart.glitzer:
        _glitzer(c, w, hoch, f);
      case Regungsart.licht:
        _licht(c, hoch, f);
    }
    c.restore();
  }

  static Paint _voll(Color f, [double a = 1]) => Paint()..color = withAlpha(f, a.clamp(0.0, 1.0));

  static void _fallend(Canvas c, math.Random w, double hoch, double t, int zahl, List<Color> farben, void Function(Canvas c, Color f, double a, double dreh) stueck) {
    for (var i = 0; i < zahl; i++) {
      final ab = w.nextDouble() * 0.35, x0 = (w.nextDouble() - 0.5) * 44, y0 = -hoch * (0.55 + w.nextDouble() * 0.5) - 4, boden = (w.nextDouble() - 0.5) * 18;
      final tempo = 26 + w.nextDouble() * 22, schwung = 5 + w.nextDouble() * 6, phase = w.nextDouble() * 6.3;
      final farbe = farben[w.nextInt(farben.length)], s = t - ab;
      if (s < 0) continue;
      final y = math.min(boden, y0 + tempo * s + 10 * s * s), liegt = y >= boden;
      final x = x0 + (liegt ? 0 : math.sin(s * 4 + phase) * schwung) + x0.sign * s * 5;
      c.save();
      c.translate(x, y);
      stueck(c, farbe, s < 0.12 ? s / 0.12 : (1.9 - t) / 0.45, liegt ? phase : phase + math.sin(s * 5 + phase) * 1.4);
      c.restore();
    }
  }

  static void _blatt(Canvas c, Color f, double a, double dreh) {
    c.rotate(dreh);
    final p = Path()
      ..moveTo(-3.6, 0)
      ..quadraticBezierTo(0, -2.8, 3.6, 0)
      ..quadraticBezierTo(0, 2.8, -3.6, 0);
    c.drawPath(p, _voll(f, a));
    c.drawLine(const Offset(-3.6, 0), const Offset(3, 0), _voll(shade(f, -0.35), a)..strokeWidth = 0.6);
  }

  static void _bluete(Canvas c, Color f, double a, double dreh) {
    c.rotate(dreh);
    c.drawOval(const Rect.fromLTRB(-2.6, -1.5, 2.6, 1.5), _voll(f, a));
  }

  static void _bogen(Canvas c, Color f, double a, double dreh) {
    c.skew(math.sin(dreh) * 0.5, math.cos(dreh) * 0.25);
    c.drawRect(const Rect.fromLTRB(-4.5, -5.5, 4.5, 5.5), _voll(shade(f, -0.35), a * 0.6));
    c.drawRect(const Rect.fromLTRB(-4, -5, 4, 5), _voll(f, a));
    for (var y = -3.0; y < 4; y += 1.8) {
      c.drawLine(Offset(-2.8, y), Offset(y == -3 ? 0.5 : 2.6, y), _voll(const Color(0xFF7A6F60), a * 0.55)..strokeWidth = 0.5);
    }
  }

  static void _flocke(Canvas c, Color f, double a, double dreh) => c.drawCircle(Offset.zero, 1.1 + dreh.abs() % 1 * 0.9, _voll(f, a));

  static void _wolke(Canvas c, math.Random w, double y, double f, Color farbe, double kraft) {
    final auf = 1 - (1 - f) * (1 - f);
    for (var i = 0; i < 9; i++) {
      final r = i / 9 * 2 * math.pi + w.nextDouble(), weit = 8 + 20 * auf * (0.6 + w.nextDouble() * 0.6);
      final m = Offset(math.cos(r) * weit, -y + math.sin(r) * weit * 0.45 - auf * 9), gross = 6 + auf * 8;
      c.drawCircle(m, gross, Paint()..shader = Gradient.radial(m, gross, [withAlpha(farbe, kraft * (1 - f)), withAlpha(farbe, 0)]));
    }
  }

  static void _tropfen(Canvas c, math.Random w, double hoch, double t) {
    const nass = Color(0xFF9FD4EE);
    final a = t > 1.1 ? (1.5 - t) / 0.4 : 1.0;
    // Ein dünner Strahl, dann fallen nur noch einzelne Tropfen.
    if (t < 1.1) {
      final wackel = math.sin(t * 40) * 0.4;
      c.drawLine(Offset(wackel, -hoch - 5), Offset(-wackel, -hoch + 5), _voll(nass, 0.9)
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round);
    }
    for (var i = 0; i < 12; i++) {
      final ab = i * 0.1, r = (w.nextDouble() - 0.5) * 26, s = (t - ab) / 0.4;
      if (s < 0 || s > 1) continue;
      c.drawCircle(Offset(r * s, -hoch + 5 - math.sin(s * math.pi) * 8 + s * 5), 1.4 * (1 - s * 0.4), _voll(nass, a));
    }
  }

  static void _spritzer(Canvas c, math.Random w, double hoch, double t, double f) {
    const nass = Color(0xFFB7E2F5);
    for (var i = 0; i < 2; i++) {
      final r = (f * 1.3 - i * 0.25).clamp(0.0, 1.0);
      if (r > 0) {
        c.drawOval(
            Rect.fromCenter(center: Offset(0, -hoch), width: 56 * r, height: 26 * r),
            _voll(nass, 1 - r)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.6);
      }
    }
    for (var i = 0; i < 16; i++) {
      final r = i / 16 * 2 * math.pi + w.nextDouble() * 0.4, v = 24 + w.nextDouble() * 30, auf = 60 + w.nextDouble() * 50;
      final p = Offset(math.cos(r) * v * t, -hoch + math.sin(r) * v * t * 0.45 - auf * t + 150 * t * t);
      if (p.dy > -hoch + 8) continue;
      c.drawCircle(p, 1.1 + w.nextDouble() * 1.2, _voll(nass, 1.1 - f * 0.5));
    }
  }

  static void _brocken(Canvas c, math.Random w, double hoch, double t) {
    for (var i = 0; i < 10; i++) {
      final x = (w.nextDouble() - 0.5) * 50, auf = 40 + w.nextDouble() * 40, gross = 0.9 + w.nextDouble() * 1.2;
      final f = i.isEven ? const Color(0xFFD9A866) : const Color(0xFF9A6A3C);
      c.drawCircle(Offset(x * t, -hoch - 2 - auf * t + 160 * t * t), gross, _voll(f, (0.9 - t) / 0.3));
    }
  }

  static void _noten(Canvas c, math.Random w, double hoch, double t) {
    const farben = [Color(0xFFFFE08A), Color(0xFFFFB1C8), Color(0xFFA9DDF4), Color(0xFFC9F0B4)];
    final erste = w.nextInt(4);
    for (var i = 0; i < 2; i++) {
      final s = t - i * 0.12, x0 = (w.nextDouble() - 0.5) * 22;
      if (s < 0) continue;
      final a = math.min(s / 0.15, (1.7 - t) / 0.6);
      c.save();
      c.translate(x0 + math.sin(s * 3.4 + i) * 7, -hoch - 10 - s * 26);
      c.rotate(math.sin(s * 3 + i) * 0.22);
      final f = farben[(erste + i) % 4];
      for (final (p, breit) in [(_voll(const Color(0xFF2A2230), a * 0.7), 1.2), (_voll(f, a), 0.0)]) {
        c.save();
        c.rotate(-0.35);
        c.drawOval(Rect.fromCenter(center: Offset.zero, width: 7 + breit, height: 5 + breit), p);
        c.restore();
        p
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 1.5 + breit;
        c.drawLine(const Offset(3, -0.5), const Offset(3, -13), p);
        c.drawPath(Path()..moveTo(3, -13)..quadraticBezierTo(4, -9.5, 8, -8), p);
      }
      c.restore();
    }
  }

  static void _funken(Canvas c, math.Random w, double hoch, double t) {
    for (var i = 0; i < 16; i++) {
      final ab = w.nextDouble() * 0.3, x = (w.nextDouble() - 0.5) * 30, tempo = 34 + w.nextDouble() * 34, phase = w.nextDouble() * 6, s = t - ab;
      if (s < 0 || s > 1.1) continue;
      final p = Offset(x * (0.3 + s) + math.sin(s * 9 + phase) * 2.5, -hoch * 0.6 - tempo * s);
      c.drawCircle(p, 3.2, _voll(const Color(0xFFFF8A2A), 0.25 * (1.1 - s)));
      c.drawCircle(p, 1.2, _voll(const Color(0xFFFFE3A0), 1.1 - s));
    }
  }

  static void _schall(Canvas c, double hoch, double t) {
    for (var i = 0; i < 3; i++) {
      final s = (t - i * 0.13) / 0.6;
      if (s < 0 || s > 1) continue;
      for (final seite in const [0.0, math.pi]) {
        c.drawArc(
            Rect.fromCircle(center: Offset(0, -hoch - 4), radius: 10 + 20 * s),
            seite - 0.6,
            1.2,
            false,
            _voll(const Color(0xFFFFEBC0), 1 - s)
              ..style = PaintingStyle.stroke
              ..strokeCap = StrokeCap.round
              ..strokeWidth = 2.2);
      }
    }
  }

  static void _bienen(Canvas c, math.Random w, double hoch, double t, double f) {
    final weit = math.sin(f * math.pi);
    for (var i = 0; i < 7; i++) {
      final p = w.nextDouble() * 6.3, v = 3 + w.nextDouble() * 3, r = 14 + w.nextDouble() * 22;
      final o = Offset(math.cos(t * v + p) * r * weit, -hoch - 6 - 14 * weit + math.sin(t * v * 1.4 + p) * r * 0.5 * weit);
      final a = math.min(1.0, weit * 3);
      c.drawOval(Rect.fromCenter(center: o.translate(0, -1.6), width: 3.4, height: 1.8 + math.sin(t * 60 + p)), _voll(const Color(0xFFFFFFFF), 0.6 * a));
      c.drawOval(Rect.fromCenter(center: o, width: 4, height: 2.6), _voll(const Color(0xFFF2B632), a));
      c.drawLine(o.translate(0.3, -1.2), o.translate(0.3, 1.2), _voll(const Color(0xFF2E2318), a)..strokeWidth = 0.9);
    }
  }

  static void _falter(Canvas c, math.Random w, double hoch, double t, double f) {
    const farben = [Color(0xFFF6D860), Color(0xFF8FC7F0), Color(0xFFF49A6B)];
    final seite = w.nextBool() ? 1 : -1;
    for (var i = 0; i < 2; i++) {
      final s = t - i * 0.25;
      if (s < 0) continue;
      final o = Offset(seite * (s * 13 + math.sin(s * 3 + i * 2) * 8), -hoch * 0.7 - s * 17 + math.sin(s * 7 + i) * 4), schlag = 0.25 + 0.75 * math.sin(s * 22).abs();
      final p = _voll(farben[(i + seite + 1) % 3], math.min(s / 0.2, (1 - f) * 4));
      c.save();
      c.translate(o.dx, o.dy);
      c.rotate(seite * 0.4);
      for (final m in const [-1, 1]) {
        c.drawOval(Rect.fromCenter(center: Offset(m * 2.6 * schlag, -1), width: 4.6 * schlag, height: 4.6), p);
        c.drawOval(Rect.fromCenter(center: Offset(m * 2 * schlag, 2), width: 3.4 * schlag, height: 3.2), p);
      }
      c.drawLine(const Offset(0, -2.4), const Offset(0, 3), _voll(const Color(0xFF3A2C22), math.min(1, (1 - f) * 4))..strokeWidth = 0.9);
      c.restore();
    }
  }

  static void _glitzer(Canvas c, math.Random w, double hoch, double f) {
    for (var i = 0; i < 7; i++) {
      final ab = w.nextDouble() * 0.5, o = Offset((w.nextDouble() - 0.5) * 40, -hoch * (0.3 + w.nextDouble() * 0.8) - 4), s = (f - ab) / 0.5;
      if (s < 0 || s > 1) continue;
      final r = math.sin(s * math.pi) * (4 + w.nextDouble() * 3);
      final stern = Path();
      for (var k = 0; k < 8; k++) {
        final weit = k.isEven ? r : r * 0.22, p = o + Offset(math.sin(k * math.pi / 4) * weit, -math.cos(k * math.pi / 4) * weit);
        k == 0 ? stern.moveTo(p.dx, p.dy) : stern.lineTo(p.dx, p.dy);
      }
      c.drawPath(stern..close(), _voll(const Color(0xFFFFF6D2), 0.95));
    }
  }

  static void _licht(Canvas c, double hoch, double f) {
    final a = (f * 4 % 2 < 1 ? 1.0 : 0.25) * (1 - f);
    final m = Offset(0, -hoch * 0.6);
    c.drawCircle(m, 46, Paint()..shader = Gradient.radial(m, 46, [withAlpha(const Color(0xFFFFF0B8), 0.75 * a), withAlpha(const Color(0xFFFFF0B8), 0)]));
  }
}

