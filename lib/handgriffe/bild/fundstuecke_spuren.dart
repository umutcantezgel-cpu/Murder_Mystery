part of 'fundstuecke.dart';

/// Umriss einer Schuhsohle: Ballen und Absatz.
(Path, Path) _sohle(double g) => (
  Path()
    ..moveTo(-1.5 * g, 0.4 * g)
    ..quadraticBezierTo(-2.3 * g, -2.6 * g, -1.3 * g, -4.6 * g)
    ..quadraticBezierTo(0.1 * g, -6.2 * g, 1.4 * g, -4.4 * g)
    ..quadraticBezierTo(2.3 * g, -2.4 * g, 1.3 * g, 0.4 * g)
    ..close(),
  Path()
    ..moveTo(-1.4 * g, 2 * g)
    ..lineTo(1.3 * g, 2 * g)
    ..quadraticBezierTo(1.6 * g, 4.9 * g, 0, 5 * g)
    ..quadraticBezierTo(-1.7 * g, 4.9 * g, -1.4 * g, 2 * g)
    ..close(),
);

/// Papillarlinien eines Fingerabdrucks um den Nullpunkt, etwa 3,2 breit und 4,4 hoch.
/// [muster]: 0 Schleife, 1 Wirbel, 2 Bogen.
Path abdruckLinien(MaterialZufall z, int muster, {double b = 1.6, double h = 2.2, double abstand = 0.23}) {
  final p = Path();
  final rand = ovalPfad(Offset.zero, b * 2, h * 2);
  final fx = z.zwischen(-0.14, 0.14), fy = z.zwischen(-0.1, 0.16), w1 = z.zwischen(0, 6), w2 = z.zwischen(0, 6), dreh = z.zwischen(-0.25, 0.25);
  double wert(double x, double y) {
    final xr = x * math.cos(dreh) - y * math.sin(dreh), yr = x * math.sin(dreh) + y * math.cos(dreh);
    final u = xr - fx, v = yr - fy;
    final welle = 0.05 * math.sin(xr * 3.1 + w1) + 0.05 * math.sin(yr * 2.7 + w2);
    return switch (muster) {
      1 => math.sqrt(u * u * 1.5 + v * v * 0.85) + welle,
      2 => yr + 0.75 * math.exp(-u * u * 1.4) * (1.1 - yr * 0.2) + welle,
      _ => v < 0 ? math.sqrt(u * u * 1.7 + v * v * 0.9) + welle : (u + v * 0.42).abs() * 1.3 + welle,
    };
  }

  // Höhenlinien des Musters über ein feines Gitter, als kurze Striche.
  const n = 34, m = 46;
  final dx = b * 2 / n, dy = h * 2 / m;
  for (var i = 0; i < n; i++) {
    for (var j = 0; j < m; j++) {
      final x = -b + i * dx, y = -h + j * dy;
      if (!rand.contains(Offset(x + dx / 2, y + dy / 2))) continue;
      final e = [wert(x, y), wert(x + dx, y), wert(x + dx, y + dy), wert(x, y + dy)];
      final lo = e.reduce(math.min), hi = e.reduce(math.max);
      for (var k = (lo / abstand).ceil(); k * abstand <= hi; k++) {
        final s = k * abstand, o = <Offset>[];
        final ecken = [Offset(x, y), Offset(x + dx, y), Offset(x + dx, y + dy), Offset(x, y + dy)];
        for (var q = 0; q < 4; q++) {
          final a = e[q], c = e[(q + 1) % 4];
          if ((a < s) != (c < s)) o.add(Offset.lerp(ecken[q], ecken[(q + 1) % 4], (s - a) / (c - a))!);
        }
        if (o.length >= 2) {
          p
            ..moveTo(o[0].dx, o[0].dy)
            ..lineTo(o[1].dx, o[1].dy);
        }
      }
    }
  }
  return p;
}

/// Spuren, die im Untergrund liegen.
final Map<String, Fundstueck> _spuren = {
  'schuhabdruck': Fundstueck(5, 12, (s) {
    final f = s.wahl(const Color(0xFF3A281A));
    final (a, b) = _sohle(1);
    for (final p in [a, b]) {
      s.c.drawPath(p, Paint()..color = f.withValues(alpha: 0.42)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.25));
      s.linie(p.shift(const Offset(0.16, 0.2)), const Color(0x44FFFFFF), 0.14);
      s.c.save();
      s.c.clipPath(p);
      for (var i = 0; i < 16; i++) {
        s.linie(Path()..moveTo(-2.4, -6 + i * 0.75)..lineTo(0, -6.4 + i * 0.75)..lineTo(2.4, -6 + i * 0.75), f.withValues(alpha: 0.5), 0.24);
      }
      s.koernung(p, 90, const Color(0x33C8A478), const Color(0x55000000));
      s.c.restore();
    }
  }, spur: true),
  'absatzabdruck': Fundstueck(4, 7, (s) {
    final f = s.wahl(const Color(0xFF3A281A));
    final a = Path()..moveTo(-1.2, 0)..quadraticBezierTo(-1.7, -2.4, 0, -3.4)..quadraticBezierTo(1.7, -2.4, 1.2, 0)..quadraticBezierTo(0, 0.8, -1.2, 0)..close();
    final b = kreisPfad(const Offset(0, 2.6), 0.62);
    for (final p in [a, b]) {
      s.c.drawPath(p, Paint()..color = f.withValues(alpha: 0.5)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.18));
      s.linie(p.shift(const Offset(0.12, 0.16)), const Color(0x44FFFFFF), 0.12);
      s.koernung(p, 40, const Color(0x33C8A478), const Color(0x55000000));
    }
  }, spur: true),
  'pfotenabdruck': Fundstueck(4, 4, (s) {
    final f = s.wahl(const Color(0xFF3A281A)).withValues(alpha: 0.5);
    final w = Paint()..color = f..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.12);
    s.c.drawPath(Path()..moveTo(-1.1, 0.9)..quadraticBezierTo(-0.9, -0.3, 0, -0.3)..quadraticBezierTo(0.9, -0.3, 1.1, 0.9)..quadraticBezierTo(0, 1.7, -1.1, 0.9)..close(), w);
    for (final (x, y) in const [(-1.4, -0.5), (-0.5, -1.4), (0.5, -1.4), (1.4, -0.5)]) {
      s.c.drawOval(Rect.fromCenter(center: Offset(x, y), width: 0.7, height: 0.95), w);
    }
  }, spur: true),
  // Vier kleine Paarhufe hintereinander, versetzt wie bei jemandem, der es eilig hat.
  'hufspur': Fundstueck(7, 12, (s) {
    final f = s.wahl(const Color(0xFF3A281A)).withValues(alpha: 0.55);
    for (final (x, y, r) in const [(-1.6, 4.2, -0.12), (1.7, 1.6, 0.1), (-1.5, -1.5, -0.06), (1.6, -4.1, 0.14)]) {
      s.c
        ..save()
        ..translate(x, y)
        ..rotate(r);
      for (final (seite, tief) in const [(-1.0, 0.0), (1.0, 0.18)]) {
        final zehe = Path()
          ..moveTo(0.14 * seite, 0.95 - tief)
          ..quadraticBezierTo(0.08 * seite, -1.1, 0.62 * seite, -1.45 + tief)
          ..quadraticBezierTo(1.35 * seite, -0.4, 1.05 * seite, 0.85)
          ..quadraticBezierTo(0.6 * seite, 1.3, 0.14 * seite, 0.95 - tief)
          ..close();
        s.c.drawPath(zehe, Paint()..color = f..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.1));
        s.linie(zehe.shift(const Offset(0.1, 0.14)), const Color(0x44FFFFFF), 0.1);
        s.koernung(zehe, 14, const Color(0x33C8A478), const Color(0x55000000));
      }
      s.c.restore();
    }
  }, spur: true),
  'fingerabdruck': Fundstueck(3.4, 4.6, (s) {
    s.c.drawPath(ovalPfad(Offset.zero, 3.2, 4.4), Paint()..color = const Color(0x14FFFFFF)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.2));
    final linien = abdruckLinien(s.z, (s.z.naechste() * 3).floor());
    // Der Schatten neben jeder Rille: Ohne ihn verschwindet ein heller Abdruck auf hellem Papier.
    if (s.farbe == null) s.linie(linien.shift(const Offset(0.05, 0.08)), const Color(0x553A2C1C), 0.09);
    s.linie(linien, s.wahl(const Color(0xB0F2EBDD)), 0.1);
  }, spur: true),
  'handabdruck': Fundstueck(10, 13, (s) {
    final f = s.wahl(const Color(0xFF8A7A68)).withValues(alpha: 0.38);
    final w = Paint()..color = f..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.3);
    s.c.drawPath(s.klecks(const Offset(0, 2.6), 3, 3, unruhe: 0.08), w);
    for (final (x, y, l, r) in const [(-2.6, -2.6, 4.2, -0.2), (-0.8, -3.9, 4.9, -0.05), (1.1, -3.6, 4.6, 0.08), (2.8, -2.2, 3.6, 0.26), (-4.4, 1.4, 3.4, -0.9)]) {
      s.c.save();
      s.c.translate(x, y);
      s.c.rotate(r);
      s.c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: 1.3, height: l), const Radius.circular(0.65)), w);
      s.c.restore();
    }
  }, spur: true),
  'fleck': Fundstueck(8, 6, (s) {
    final f = s.wahl(const Color(0xFF5A3216));
    final p = s.klecks(Offset.zero, 3.4, 2.6, unruhe: 0.2);
    s.c.drawPath(p, Paint()..color = f.withValues(alpha: 0.34));
    s.linie(p, f.withValues(alpha: 0.55), 0.22);
    for (var i = 0; i < 6; i++) {
      final w = s.z.zwischen(0, math.pi * 2), r = s.z.zwischen(3.6, 4.6);
      s.kreis(Offset(math.cos(w) * r, math.sin(w) * r * 0.75), s.z.zwischen(0.1, 0.34), f.withValues(alpha: 0.42));
    }
  }, spur: true, eben: true),
  'tassenrand': Fundstueck(7, 7, (s) {
    final f = s.wahl(const Color(0xFF6A3E1C));
    s.linie(Path()..addArc(Rect.fromCircle(center: Offset.zero, radius: 3), 0.4, 5.2), f.withValues(alpha: 0.58), 0.42);
    s.linie(Path()..addArc(Rect.fromCircle(center: Offset.zero, radius: 3.14), 0.5, 4.6), ton(f, -0.12).withValues(alpha: 0.75), 0.15);
    // Innen steht der eingetrocknete Rest ein wenig hoch und fängt Licht.
    s.linie(Path()..addArc(Rect.fromCircle(center: Offset.zero, radius: 2.76), 2.2, 2.6), const Color(0x4DFFEBCB), 0.09);
    s.kreis(const Offset(2.9, -1.6), 0.24, f.withValues(alpha: 0.5));
  }, spur: true, eben: true),
  'kratzer': Fundstueck(9, 4, (s) {
    for (var i = 0; i < 4; i++) {
      final y = -1.2 + i * 0.75, l = s.z.zwischen(2.6, 4.2);
      final p = Path()..moveTo(-l, y + s.z.zwischen(-0.4, 0.4))..quadraticBezierTo(0, y - 0.5, l, y + s.z.zwischen(-0.3, 0.6));
      s.linie(p, s.wahl(const Color(0xFFE6CFA6)).withValues(alpha: 0.75), 0.17);
      s.linie(p.shift(const Offset(0.08, 0.13)), const Color(0x88000000), 0.09);
    }
  }, spur: true),
  'staubrand': Fundstueck(10, 8, (s) => _staubluecke(s, eckPfad(Offset.zero, 8.8, 6.8, 0.4)), spur: true),
  // Dieselbe Lücke in der Form dessen, was fehlt: ein Brieföffner, eine Münze, ein Hammer.
  'staubklinge': Fundstueck(16, 5, (s) {
    _staubluecke(
      s,
      Path()
        ..moveTo(-7.4, -0.7)
        ..lineTo(-2.4, -0.7)
        ..lineTo(-2.3, -1.4)
        ..lineTo(-1.6, -1.4)
        ..lineTo(-1.5, -0.6)
        ..lineTo(5.6, -0.5)
        ..lineTo(7.2, 0)
        ..lineTo(5.6, 0.5)
        ..lineTo(-1.5, 0.6)
        ..lineTo(-1.6, 1.4)
        ..lineTo(-2.3, 1.4)
        ..lineTo(-2.4, 0.7)
        ..lineTo(-7.4, 0.7)
        ..quadraticBezierTo(-8.1, 0, -7.4, -0.7)
        ..close(),
    );
  }, spur: true),
  'staubkreis': Fundstueck(9, 9, (s) => _staubluecke(s, kreisPfad(Offset.zero, 3.2)), spur: true),
  'staubhammer': Fundstueck(16, 8, (s) {
    _staubluecke(
      s,
      Path()
        ..moveTo(-7.2, -0.6)
        ..lineTo(3.4, -0.5)
        ..lineTo(3.4, -2.6)
        ..quadraticBezierTo(5, -3.2, 6.4, -2.6)
        ..lineTo(6.4, 2.6)
        ..quadraticBezierTo(5, 3.2, 3.4, 2.6)
        ..lineTo(3.4, 0.5)
        ..lineTo(-7.2, 0.6)
        ..quadraticBezierTo(-7.8, 0, -7.2, -0.6)
        ..close(),
    );
  }, spur: true),
  'schleifspur': Fundstueck(16, 5, (s) {
    for (final y in const [-1.3, 1.3]) {
      final p = Path()..moveTo(-8, y + 0.4)..quadraticBezierTo(-1, y - 0.8, 8, y + s.z.zwischen(-0.4, 0.4));
      s.c.drawPath(p, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.9..strokeCap = StrokeCap.round..color = s.wahl(const Color(0xFF2A1C12)).withValues(alpha: 0.4)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.25));
      s.linie(p.shift(const Offset(0.1, 0.45)), const Color(0x44FFFFFF), 0.12);
    }
  }, spur: true),
  'reifenspur': Fundstueck(9, 22, (s) {
    final f = s.wahl(const Color(0xFF241A12));
    s.c.drawRect(const Rect.fromLTRB(-2.4, -11, 2.4, 11), Paint()..color = f.withValues(alpha: 0.28)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.3));
    for (var i = 0; i < 22; i++) {
      final y = -10.6 + i * 1;
      s.linie(Path()..moveTo(-2.2, y)..lineTo(-0.3, y + 0.55)..moveTo(2.2, y)..lineTo(0.3, y + 0.55), f.withValues(alpha: 0.55), 0.3);
    }
  }, spur: true),
  'durchdruck': Fundstueck(12, 7, (s) {
    // Eingedrückte Schrift vom Blatt darüber: nur im schrägen Licht zu lesen.
    // Eine Rille hat zwei Seiten: Die eine fängt das Licht, die andere liegt im Schatten.
    const feld = Rect.fromLTRB(-5.4, -2.8, 5.4, 2.8);
    final samen = (s.z.naechste() * 100000).floor();
    Stift(s.c, samen).schrift(feld.shift(const Offset(0.06, 0.11)), 3, const Color(0x59402F1C), breite: 0.15);
    Stift(s.c, samen).schrift(feld, 3, const Color(0xB3FFFFFF), breite: 0.17);
  }, spur: true),
  'pulver': Fundstueck(6, 5, (s) {
    final f = s.wahl(_weiss);
    s.hauch(Offset.zero, 2.6, f.withValues(alpha: 0.5));
    for (var i = 0; i < 90; i++) {
      final w = s.z.zwischen(0, math.pi * 2), r = math.pow(s.z.naechste(), 0.8) * 2.8;
      s.kreis(Offset(math.cos(w) * r, math.sin(w) * r * 0.8), s.z.zwischen(0.04, 0.13), f.withValues(alpha: 0.8));
    }
  }, spur: true, eben: true),
};

/// Hier lag lange etwas mit dem Umriss [p]: Dort ist es sauber, ringsum liegt Staub.
void _staubluecke(Stift s, Path p) {
  s.c.save();
  s.c.clipPath(Path()..fillType = PathFillType.evenOdd..addRect(p.getBounds().inflate(6))..addPath(p, Offset.zero));
  s.c.drawPath(p, Paint()..style = PaintingStyle.stroke..strokeWidth = 3.6..color = const Color(0x55E9E0D0)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.8));
  s.c.restore();
  s.c.drawPath(p, Paint()..color = const Color(0x22000000));
  s.linie(p, const Color(0x55F1E8D6), 0.14);
}
