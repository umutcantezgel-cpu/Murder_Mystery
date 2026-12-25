import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'stadt.dart';

/// Farben der Stadt bei Nacht.
abstract final class StadtFarbe {
  static const grund = Color(0xFF0D161D);
  static const schnee = Color(0xFF26343E);
  static const strasse = Color(0xFF3A4852);
  static const strasseSchnee = Color(0xFF5A6A74);
  static const lampe = Color(0xFFFFC873);
  static const wasser = Color(0xFF123A4C);
  static const wasserHell = Color(0xFF1E5468);
  static const gleis = Color(0xFF77624A);
  static const strich = Color(0xFFFFC25A);
  static const freund = Color(0xFF8FE0C8);
  static const zweifel = Color(0xFF9AA5AB);
}

/// Die Stadt von oben, ohne alles, was sich bewegt: Kanal, Gassen, Dächer, Wahrzeichen.
class StadtMaler extends CustomPainter {
  StadtMaler(this.stadt, {this.schnee = false, this.gesperrt = const {}, required this.schrift, required this.richtung, this.namen = true});
  final Stadt stadt;
  final bool schnee, namen;
  final Set<String> gesperrt;
  final TextStyle schrift;
  final TextDirection richtung;

  @override
  void paint(Canvas c, Size g) {
    final u = g.width / Stadt.breite;
    c
      ..save()
      ..clipRect(Offset.zero & g)
      ..scale(u)
      ..drawRect(const Rect.fromLTWH(0, 0, Stadt.breite, Stadt.hoehe), Paint()..color = schnee ? StadtFarbe.schnee : StadtFarbe.grund);
    _gruen(c);
    _daecher(c);
    _kanal(c);
    _bahn(c);
    _gassen(c);
    for (final z in stadt.zeichen.values) {
      c
        ..save()
        ..translate(z.ort.dx, z.ort.dy);
      maleZeichen(c, z.bild);
      c.restore();
    }
    for (final h in stadt.haeuser.values) {
      h.anleger ? _steg(c, h) : _haus(c, h);
    }
    c.restore();
    if (namen) _namen(c, u);
    // Der Rand liegt im Dunkeln, wie unter einer Lampe im Wagen.
    c.drawRect(
      Offset.zero & g,
      Paint()..shader = const RadialGradient(radius: 0.86, colors: [Color(0x00000000), Color(0x00000000), Color(0x8C04080C)], stops: [0, 0.62, 1]).createShader(Offset.zero & g),
    );
  }

  static double _abstandZu(List<Offset> linie, Offset p) {
    var klein = double.infinity;
    for (var i = 1; i < linie.length; i++) {
      final a = linie[i - 1], d = linie[i] - a, t = (((p - a).dx * d.dx + (p - a).dy * d.dy) / d.distanceSquared).clamp(0.0, 1.0);
      klein = math.min(klein, (p - a - d * t).distance);
    }
    return klein;
  }

  /// Drüben überm Kanal liegt der Prater.
  bool _imPrater(Offset p) {
    for (var i = 1; i < stadt.kanal.length; i++) {
      final a = stadt.kanal[i - 1], b = stadt.kanal[i];
      if (p.dy >= a.dy && p.dy <= b.dy) return p.dx > a.dx + (b.dx - a.dx) * (p.dy - a.dy) / (b.dy - a.dy);
    }
    return false;
  }

  void _gruen(Canvas c) {
    final z = math.Random(3), baum = Paint(), licht = Paint()..color = const Color(0x1FBFE0C0);
    for (var i = 0; i < 620; i++) {
      final p = Offset(60 + z.nextDouble() * 60, z.nextDouble() * 62);
      if (!_imPrater(p) || _abstandZu(stadt.kanal, p) < 5 || _nah(p, 2.2)) continue;
      final r = 0.7 + z.nextDouble() * 0.9;
      baum.color = Color.lerp(schnee ? const Color(0xFF4A5E62) : const Color(0xFF16301F), schnee ? const Color(0xFF6E8286) : const Color(0xFF234A30), z.nextDouble())!;
      c
        ..drawCircle(p, r, baum)
        ..drawCircle(p + Offset(-r * 0.25, -r * 0.3), r * 0.5, licht);
    }
  }

  bool _nah(Offset p, double haus) =>
      stadt.wege.any((w) => _abstandZu([w.$1.ort, w.$2.ort], p) < 1.9) ||
      stadt.haeuser.values.any((h) => (h.ort - p).distance < haus + 1.6) ||
      stadt.zeichen.values.any((h) => (h.ort - p).distance < haus + 2.4);

  void _daecher(Canvas c) {
    final z = math.Random(11), dach = Paint(), rand = Paint()..color = const Color(0x55000000), fenster = Paint();
    for (var y = 1.6; y < Stadt.hoehe; y += 3.1) {
      for (var x = 1.6; x < Stadt.breite; x += 3.5) {
        final p = Offset(x + z.nextDouble() * 1.1, y + z.nextDouble() * 0.9), hell = z.nextDouble(), b = 1.9 + z.nextDouble() * 1.1, h = 1.5 + z.nextDouble() * 0.9, brennt = z.nextDouble(), wo = z.nextDouble();
        if (_imPrater(p) || _abstandZu(stadt.kanal, p) < 5.4 || _abstandZu(stadt.bahn, p) < 2.1 || stadt.bims.any((b) => _abstandZu(b, p) < 1.8) || _nah(p, 1.5)) continue;
        final r = Rect.fromCenter(center: p, width: b, height: h);
        dach.color = Color.lerp(schnee ? const Color(0xFF52626C) : const Color(0xFF17232C), schnee ? const Color(0xFF7C8D97) : const Color(0xFF283844), hell)!;
        c
          ..drawRect(r.shift(const Offset(0.25, 0.3)), rand)
          ..drawRect(r, dach)
          ..drawLine(r.centerLeft, r.centerRight, rand..strokeWidth = 0.14);
        if (brennt < 0.26) {
          fenster.color = StadtFarbe.lampe.withValues(alpha: 0.35 + 0.4 * wo);
          c.drawRect(Rect.fromLTWH(r.left + 0.2 + wo * (b - 0.8), r.bottom - 0.6, 0.4, 0.4), fenster);
        }
      }
    }
  }

  static Path _linie(List<Offset> l) => Path()..addPolygon(l, false);

  void _kanal(Canvas c) {
    Paint p(Color f, double b) => Paint()
      ..color = f
      ..style = PaintingStyle.stroke
      ..strokeWidth = b
      ..strokeJoin = StrokeJoin.round;
    final weg = _linie(stadt.kanal);
    c
      ..drawPath(weg, p(const Color(0xFF060C11), 8))
      ..drawPath(weg, p(StadtFarbe.wasser, 6.6))
      ..drawPath(weg, p(StadtFarbe.wasserHell.withValues(alpha: 0.55), 3));
    // Laternen spiegeln sich im Wasser.
    final z = math.Random(5), glanz = Paint()..strokeWidth = 0.2;
    for (final m in weg.computeMetrics()) {
      for (var s = 2.0; s < m.length; s += 1.7) {
        final t = m.getTangentForOffset(s)!, quer = Offset(-t.vector.dy, t.vector.dx) * (z.nextDouble() * 5 - 2.5);
        glanz.color = Color.lerp(const Color(0xFF9FD4E0), StadtFarbe.lampe, z.nextDouble())!.withValues(alpha: 0.1 + 0.25 * z.nextDouble());
        c.drawLine(t.position + quer, t.position + quer + t.vector * (0.5 + z.nextDouble()), glanz);
      }
    }
  }

  void _bahn(Canvas c) {
    final weg = _linie(stadt.bahn);
    c.drawPath(
      weg,
      Paint()
        ..color = const Color(0xFF241D18)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    final schwelle = Paint()
      ..color = StadtFarbe.gleis.withValues(alpha: 0.7)
      ..strokeWidth = 0.28;
    for (final m in weg.computeMetrics()) {
      for (var s = 0.0; s < m.length; s += 0.9) {
        final t = m.getTangentForOffset(s)!, quer = Offset(-t.vector.dy, t.vector.dx) * 0.75;
        c.drawLine(t.position - quer, t.position + quer, schwelle);
      }
      for (final seite in const [-0.42, 0.42]) {
        final gleis = Path();
        for (var s = 0.0; s <= m.length; s += 1.5) {
          final t = m.getTangentForOffset(s)!, p = t.position + Offset(-t.vector.dy, t.vector.dx) * seite;
          s == 0 ? gleis.moveTo(p.dx, p.dy) : gleis.lineTo(p.dx, p.dy);
        }
        c.drawPath(
          gleis,
          Paint()
            ..color = const Color(0xFFB9A98F)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.16,
        );
      }
    }
  }

  void _gassen(Canvas c) {
    final farbe = schnee ? StadtFarbe.strasseSchnee : StadtFarbe.strasse;
    final rand = Paint()
      ..color = const Color(0xFF070D12)
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    final strasse = Paint()
      ..color = farbe
      ..strokeWidth = 1.7
      ..strokeCap = StrokeCap.round;
    for (final (a, b) in stadt.wege) {
      c.drawLine(a.ort, b.ort, rand);
    }
    for (final (a, b) in stadt.wege) {
      c.drawLine(a.ort, b.ort, strasse);
    }
    final schiene = Paint()
      ..color = const Color(0xFFC9A46A).withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.22;
    for (final b in stadt.bims) {
      c
        ..drawPath(_linie([for (final p in b) p + const Offset(0.32, 0.32)]), schiene)
        ..drawPath(_linie([for (final p in b) p - const Offset(0.32, 0.32)]), schiene);
    }
    final hof = Paint()..color = StadtFarbe.lampe.withValues(alpha: 0.1), lampe = Paint()..color = StadtFarbe.lampe.withValues(alpha: 0.85);
    for (final (a, b) in stadt.wege) {
      final d = b.ort - a.ort, n = (d.distance / 4).floor();
      for (var i = 1; i < n; i++) {
        final p = a.ort + d * (i / n) + Offset(-d.dy, d.dx) / d.distance * (i.isEven ? 1.05 : -1.05);
        c
          ..drawCircle(p, 1.1, hof)
          ..drawCircle(p, 0.17, lampe);
      }
    }
    for (final e in stadt.ecken.values) {
      c
        ..drawCircle(e.ort, 1.35, Paint()..color = farbe)
        ..drawCircle(e.ort, 0.62, Paint()..color = const Color(0xFFE9D7AE));
    }
    // Verwehte Gassen: ein Schneehaufen und zwei Latten.
    for (final (a, b) in stadt.wege) {
      if (!gesperrt.contains(Stadt.strecke(a.id, b.id))) continue;
      final m = Offset.lerp(a.ort, b.ort, 0.5)!;
      c.drawOval(Rect.fromCenter(center: m, width: 5.6, height: 3.4), Paint()..color = const Color(0xFFE6EEF2));
      final latte = Paint()
        ..color = const Color(0xFFD2432C)
        ..strokeWidth = 0.7
        ..strokeCap = StrokeCap.round;
      c
        ..drawLine(m + const Offset(-1.5, -1.1), m + const Offset(1.5, 1.1), latte)
        ..drawLine(m + const Offset(1.5, -1.1), m + const Offset(-1.5, 1.1), latte);
    }
  }

  void _haus(Canvas c, Haus h) {
    final r = Rect.fromCenter(center: h.ort, width: 3.5, height: 2.7), z = math.Random((h.ort.dx * 31 + h.ort.dy * 7).round());
    c
      ..drawRect(r.shift(const Offset(0.35, 0.45)), Paint()..color = const Color(0x77000000))
      ..drawRect(r, Paint()..color = schnee ? const Color(0xFF9C8F86) : const Color(0xFF6A4632))
      ..drawRect(Rect.fromLTRB(r.left, r.top, r.right, r.center.dy), Paint()..color = schnee ? const Color(0xFFDDE5E9) : const Color(0xFF7E553B))
      ..drawRect(
        r,
        Paint()
          ..color = const Color(0xFFE3B878).withValues(alpha: 0.75)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.18,
      );
    for (var i = 0; i < 3; i++) {
      final an = z.nextDouble() < 0.5;
      c.drawRect(Rect.fromLTWH(r.left + 0.45 + i * 1.02, r.center.dy + 0.35, 0.55, 0.6), Paint()..color = an ? const Color(0xFFFFD98C) : const Color(0xFF2B1D16));
    }
  }

  void _steg(Canvas c, Haus h) {
    final holz = Paint()
      ..color = const Color(0xFF9A7448)
      ..strokeWidth = 0.55
      ..strokeCap = StrokeCap.round;
    c.drawCircle(h.ort, 1.9, Paint()..color = const Color(0x66000000));
    for (var i = -2; i <= 2; i++) {
      c.drawLine(h.ort + Offset(i * 0.62 - 0.6, 1.1), h.ort + Offset(i * 0.62 + 0.6, -1.1), holz);
    }
    c.drawCircle(h.ort + const Offset(1.9, -1.2), 0.34, Paint()..color = const Color(0xFFFF8A5A));
  }

  void _namen(Canvas c, double u) {
    for (final z in stadt.zeichen.values) {
      final t = TextPainter(
        text: TextSpan(text: z.name.text, style: schrift.copyWith(shadows: const [Shadow(color: Color(0xFF04080C), blurRadius: 4), Shadow(color: Color(0xFF04080C), blurRadius: 2)])),
        textDirection: richtung,
        textAlign: TextAlign.center,
        maxLines: 2,
      );
      t.layout(maxWidth: math.max(17 * u, (t..layout()).minIntrinsicWidth));
      final x = (z.ort.dx * u - t.width / 2).clamp(3.0, Stadt.breite * u - t.width - 3), y = math.min((z.ort.dy + 2.7) * u, Stadt.hoehe * u - t.height - 2);
      t.paint(c, Offset(x, y));
    }
  }

  @override
  bool shouldRepaint(StadtMaler a) => a.stadt != stadt || a.schnee != schnee || a.schrift != schrift || a.namen != namen;
}

/// Ein Wahrzeichen um den Nullpunkt, rund sechs Felder groß.
void maleZeichen(Canvas c, String bild) {
  Paint p(int f) => Paint()..color = Color(f);
  Paint s(int f, double b) => Paint()
    ..color = Color(f)
    ..style = PaintingStyle.stroke
    ..strokeWidth = b
    ..strokeCap = StrokeCap.round;
  c.drawOval(const Rect.fromLTWH(-3.4, 0.9, 6.8, 2), p(0x66000000));
  switch (bild) {
    case 'kirche':
      c
        ..drawRect(const Rect.fromLTRB(-2.6, -0.4, 1.2, 1.8), p(0xFFB79A72))
        ..drawPath(Path()..addPolygon(const [Offset(-2.9, -0.4), Offset(-0.7, -1.8), Offset(1.5, -0.4)], true), p(0xFF8C3F30))
        ..drawRect(const Rect.fromLTRB(0.9, -2.6, 2.5, 1.8), p(0xFFCBAF85))
        ..drawPath(Path()..addPolygon(const [Offset(0.7, -2.6), Offset(1.7, -5.4), Offset(2.7, -2.6)], true), p(0xFF3F7A6A))
        ..drawCircle(const Offset(1.7, -1.5), 0.5, p(0xFFFFE9B0));
    case 'riesenrad':
      const m = Offset(0, -1.6);
      final speiche = s(0xFFC8503A, 0.16);
      for (var i = 0; i < 12; i++) {
        final w = i * math.pi / 6;
        c.drawLine(m, m + Offset(math.cos(w), math.sin(w)) * 3.4, speiche);
      }
      c
        ..drawCircle(m, 3.4, s(0xFFE0674A, 0.32))
        ..drawPath(Path()..addPolygon(const [Offset(-1.9, 2), Offset(0, -1.6), Offset(1.9, 2)], false), s(0xFFB9A98F, 0.36));
      for (var i = 0; i < 12; i++) {
        final w = i * math.pi / 6 + 0.26;
        c.drawRect(Rect.fromCenter(center: m + Offset(math.cos(w), math.sin(w)) * 3.4, width: 0.8, height: 0.6), p(i == 3 ? 0xFFFFE08A : 0xFFA33A2C));
      }
    case 'gaswerk':
      for (final o in const [Offset(1.9, -1.4), Offset(-1.9, -1), Offset(0.2, 1)]) {
        c
          ..drawRect(Rect.fromCenter(center: o, width: 3.3, height: 2.6), p(0xFF8A4B38))
          ..drawOval(Rect.fromCenter(center: o + const Offset(0, -1.3), width: 3.3, height: 1.5), p(0xFFB4705A))
          ..drawOval(Rect.fromCenter(center: o + const Offset(0, -1.5), width: 2.2, height: 0.9), p(0xFF6F8C90));
      }
    case 'schlot':
      c
        ..drawRect(const Rect.fromLTRB(-2.4, 0, 1, 1.9), p(0xFF7C4634))
        ..drawPath(Path()..addPolygon(const [Offset(1.1, 1.9), Offset(1.45, -4.2), Offset(2.15, -4.2), Offset(2.5, 1.9)], true), p(0xFFA85A40))
        ..drawRect(const Rect.fromLTRB(1.4, -3.6, 2.2, -3.1), p(0xFFE8DCC0));
      for (final (x, y, r, a) in const [(2.2, -5.0, 0.7, 0x66), (3.1, -5.8, 1.0, 0x44), (4.4, -6.3, 1.3, 0x28)]) {
        c.drawCircle(Offset(x, y), r, Paint()..color = const Color(0xFFD8DEE2).withAlpha(a));
      }
    case 'halle':
      c
        ..drawRect(const Rect.fromLTRB(-3, -0.6, 3, 1.8), p(0xFF8D8064))
        ..drawPath(
          Path()
            ..moveTo(-3.2, -0.6)
            ..quadraticBezierTo(0, -3.8, 3.2, -0.6)
            ..close(),
          p(0xFF52716E),
        );
      for (var i = 0; i < 4; i++) {
        c.drawRect(Rect.fromLTWH(-2.5 + i * 1.35, 0.1, 0.8, 1), p(0xFFFFD98C));
      }
    case 'klinik':
      c
        ..drawRect(const Rect.fromLTRB(-3, -1.2, 3, 1.8), p(0xFFC9C2B2))
        ..drawRect(const Rect.fromLTRB(-0.5, -3.6, 0.5, -1), p(0xFFD2432C))
        ..drawRect(const Rect.fromLTRB(-1.3, -2.8, 1.3, -1.8), p(0xFFD2432C));
      for (var i = 0; i < 5; i++) {
        c.drawRect(Rect.fromLTWH(-2.6 + i * 1.1, -0.4, 0.55, 0.7), p(i == 2 ? 0xFFFFD98C : 0xFF5F6E74));
      }
    case 'burg':
      c.drawRect(const Rect.fromLTRB(-3, -1, 3, 1.8), p(0xFF9A5A40));
      for (var i = 0; i < 5; i++) {
        c.drawRect(Rect.fromLTWH(-3 + i * 1.3, -1.7, 0.8, 0.8), p(0xFF9A5A40));
      }
      c
        ..drawRect(const Rect.fromLTRB(-0.9, -2.8, 0.9, 1.8), p(0xFFB4705A))
        ..drawRect(const Rect.fromLTRB(-0.4, 0.4, 0.4, 1.8), p(0xFF2B1D16));
    case 'turm':
      c
        ..drawRect(const Rect.fromLTRB(-1.9, -3.4, 1.9, 1.9), p(0xFF6E7478))
        ..drawRect(const Rect.fromLTRB(-2.7, -3.2, 2.7, -2.2), p(0xFF848B90))
        ..drawRect(const Rect.fromLTRB(-1.9, -3.4, -0.6, 1.9), p(0x33FFFFFF));
      for (final o in const [Offset(-2.2, -3.3), Offset(2.2, -3.3), Offset(0, -3.6)]) {
        c.drawCircle(o, 0.55, p(0xFF5A6064));
      }
    case 'oval':
      c
        ..drawOval(const Rect.fromLTRB(-3.8, -2.4, 3.8, 2.4), p(0xFF8E979C))
        ..drawOval(const Rect.fromLTRB(-2.5, -1.4, 2.5, 1.4), p(0xFF2F6B3C))
        ..drawOval(const Rect.fromLTRB(-2.9, -1.75, 2.9, 1.75), s(0xFFB5653C, 0.45));
  }
}
