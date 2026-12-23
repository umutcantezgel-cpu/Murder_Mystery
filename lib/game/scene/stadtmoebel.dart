import 'dart:math' as math;
import 'dart:ui';

import 'package:mordakte_core/mordakte_core.dart' show Rng;

import 'iso_pen.dart';
import 'kulisse_altstadt.dart';
import 'palette.dart';

/// Was auf Gassen und Plätzen steht (Gestalten `stadt_…`): Plakatsäule,
/// Brunnen, Marktstand, Bank, Haltestelle, Kiosk, Bücherkarren.
class Stadtmoebel {
  Stadtmoebel(this.pal, {bool schnee = false}) : _stadt = Altstadt(0, 0, pal, schnee: schnee);

  final ScenePalette pal;
  final Altstadt _stadt;

  static const _schwarz = Color(0xFF000000), _eisen = Color(0xFF2A2D33);

  /// So viel ragt die Zeichnung über die eigene Kachel hinaus: seitlich
  /// (Bildpunkte) und nach oben (Kachelhöhen).
  static (double, double) ueberstand(String g) => switch (g) {
        'stadt_brunnen' => (46, 1.3),
        'stadt_teich' => (150, 1.4),
        'stadt_stand' => (40, 0.2),
        'stadt_bank' || 'stadt_raeder' => (16, 0.4),
        'stadt_halt' => (22, 1.5),
        'stadt_kiosk' => (18, 0.5),
        _ => (10, 0.25),
      };

  bool paint(IsoPen pen, String g, Rng rng) {
    switch (g) {
      case 'stadt_leer':
        break;
      case 'stadt_litfass':
        _stadt.litfass(pen, rng);
      case 'stadt_brunnen':
        _stadt.brunnen(pen);
      case 'stadt_teich':
        _teich(pen, rng);
      case 'stadt_stand':
        _stadt.marktstand(pen, rng);
      case 'stadt_bank':
        _stadt.bank(pen);
      case 'stadt_kuebel':
        _stadt.kuebel(pen, rng);
      case 'stadt_raeder':
        _stadt.raeder(pen, rng);
      case 'stadt_kandelaber':
        _stadt.kandelaber(pen);
      case 'stadt_poller':
        _stadt.poller(pen);
      case 'stadt_halt':
        _halt(pen);
      case 'stadt_kiosk':
        _kiosk(pen, rng);
      case 'stadt_karren':
        _karren(pen, rng);
      default:
        return false;
    }
    return true;
  }

  /// Teich im Park: Ufer aus Feldsteinen, Seerosen, Schilf und drei Enten.
  void _teich(IsoPen pen, Rng rng) {
    final c = pen.c;
    // Uferlinie um die Kachel herum, in alle Richtungen etwas anders weit.
    const weiten = [2.42, 2.3, 1.72, 1.42, 1.5, 1.86, 2.3, 2.46, 2.2, 1.62, 1.4, 1.44, 1.8, 2.25];
    Path ufer(double mehr) {
      final punkte = [
        for (final (i, r) in weiten.indexed)
          pen.p(0.5 + math.cos(i * math.pi * 2 / weiten.length) * (r + mehr), 0.5 + math.sin(i * math.pi * 2 / weiten.length) * (math.min(r, 1.55) + mehr) * 0.94, 0),
      ];
      final mitten = [for (var i = 0; i < punkte.length; i++) (punkte[i] + punkte[(i + 1) % punkte.length]) / 2];
      final p = Path()..moveTo(mitten.last.dx, mitten.last.dy);
      for (var i = 0; i < punkte.length; i++) {
        p.quadraticBezierTo(punkte[i].dx, punkte[i].dy, mitten[i].dx, mitten[i].dy);
      }
      return p..close();
    }

    final rand = ufer(0.16), wasser = ufer(-0.02), feld = wasser.getBounds();
    c
      ..drawPath(rand, pen.fill(withAlpha(const Color(0xFF3A4A2C), 0.9)))
      ..drawPath(wasser.shift(const Offset(0, -1.5)), pen.fill(const Color(0xFF2B3A33)))
      ..drawPath(
        wasser,
        Paint()..shader = Gradient.linear(feld.topLeft, feld.bottomRight, [mix(const Color(0xFF7FA9B4), pal.fog, 0.1), mix(const Color(0xFF3F6F78), pal.fog, 0.1), mix(const Color(0xFF274C56), pal.fog, 0.1)], const [0, 0.55, 1]),
      );
    c.save();
    c.clipPath(wasser);
    // Himmel und Ringe auf dem Wasser.
    for (var i = 0; i < 9; i++) {
      final u = -1.6 + rng.nextDouble() * 4, v = -0.7 + rng.nextDouble() * 2.4, b = 0.25 + rng.nextDouble() * 0.5;
      c.drawLine(pen.p(u, v, 0), pen.p(u + b, v - b, 0), pen.stroke(withAlpha(const Color(0xFFE6F3F4), 0.16 + rng.nextDouble() * 0.16), 1.1));
    }
    c.restore();
    // Feldsteine am Ufer.
    for (final m in rand.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 9 + rng.nextDouble() * 5) {
        final o = m.getTangentForOffset(d)!.position, g = 3.4 + rng.nextDouble() * 2.6;
        final ton = shade(mix(const Color(0xFF8E8A80), pal.fog, 0.12), rng.nextDouble() * 0.3 - 0.15);
        c
          ..drawOval(Rect.fromCenter(center: o.translate(0, 1.2), width: g * 2.1, height: g * 1.2), pen.fill(shade(ton, -0.45)))
          ..drawOval(Rect.fromCenter(center: o, width: g * 2, height: g * 1.1), pen.fill(ton));
      }
    }
    // Seerosen.
    for (final (u, v, r) in const [(-0.9, 0.9, 0.17), (-0.6, 1.2, 0.13), (-1.15, 0.55, 0.12), (1.9, -0.1, 0.15), (2.1, 0.25, 0.12)]) {
      final blatt = pen.groundOval(u, v, 0, r);
      c.drawArc(blatt, 0.5, 5.6, true, pen.fill(mix(const Color(0xFF5E8F4C), pal.fog, 0.1)));
      if (r > 0.14) c.drawCircle(blatt.center.translate(0, -2), 2.4, pen.fill(const Color(0xFFF3D6E0)));
    }
    // Schilf an den schmalen Enden.
    for (final (u, v) in const [(-1.75, 0.1), (-1.6, -0.2), (-1.9, 0.4), (2.6, 1.0), (2.4, 1.25)]) {
      for (var i = 0; i < 4; i++) {
        final fuss = pen.p(u + rng.nextDouble() * 0.2, v + rng.nextDouble() * 0.2, 0), h = 15 + rng.nextDouble() * 12, neig = rng.nextDouble() * 6 - 3;
        c.drawLine(fuss, fuss.translate(neig, -h), pen.stroke(mix(const Color(0xFF6C8A4A), pal.fog, 0.1), 1.3));
        if (i == 0) c.drawLine(fuss.translate(neig, -h), fuss.translate(neig * 1.1, -h - 5), pen.stroke(const Color(0xFF6B4A2E), 2.6));
      }
    }
    for (final (u, v, kopf, rechts) in const [(0.3, 0.4, Color(0xFF2F6B4C), true), (0.75, 0.75, Color(0xFF8A6A48), true), (1.3, 0.2, Color(0xFF8A6A48), false)]) {
      _ente(pen, pen.p(u, v, 0), kopf, rechts);
    }
  }

  void _ente(IsoPen pen, Offset o, Color kopf, bool rechts) {
    final c = pen.c, r = rechts ? 1.0 : -1.0;
    c
      ..drawOval(Rect.fromCenter(center: o.translate(0, 1.4), width: 21, height: 6.4), pen.fill(const Color(0x40E6F3F4)))
      ..drawPath(
        Path()
          ..moveTo(o.dx - 7.5 * r, o.dy - 4.4)
          ..quadraticBezierTo(o.dx - 5 * r, o.dy + 2.4, o.dx + 1 * r, o.dy + 1.8)
          ..quadraticBezierTo(o.dx + 7 * r, o.dy + 1.6, o.dx + 6.4 * r, o.dy - 3)
          ..quadraticBezierTo(o.dx + 1 * r, o.dy - 5.6, o.dx - 7.5 * r, o.dy - 4.4)
          ..close(),
        pen.fill(const Color(0xFFB9AC98)),
      )
      ..drawOval(Rect.fromCenter(center: o.translate(-0.8 * r, -1.8), width: 8, height: 3.6), pen.fill(const Color(0xFF8E8070)))
      ..drawCircle(o.translate(6 * r, -7), 3, pen.fill(kopf))
      ..drawLine(o.translate(5 * r, -4.4), o.translate(6 * r, -3), pen.stroke(const Color(0xFFF2EBDD), 1.8))
      ..drawLine(o.translate(8.4 * r, -6.6), o.translate(11.4 * r, -6), pen.stroke(const Color(0xFFE0A63C), 1.9))
      ..drawCircle(o.translate(7 * r, -7.6), 0.6, pen.fill(const Color(0xFF14181A)));
  }

  /// Haltestelle: Bank, Mast mit rundem Schild und Fahrplankasten, ohne Schrift.
  void _halt(IsoPen pen) {
    final c = pen.c;
    _stadt.bank(pen);
    final a = pen.p(1.0, 0.25, 0), b = pen.p(1.0, 0.25, 1.86);
    c.drawLine(a, b, pen.stroke(_eisen, 2.6));
    final m = b.translate(0, 2);
    c
      ..drawCircle(m, 8.6, pen.fill(const Color(0xFF2C5E3F)))
      ..drawCircle(m, 7.2, pen.fill(const Color(0xFFF0CE4C)));
    // Straßenbahn als Zeichen.
    final bahn = pen.fill(const Color(0xFF2C5E3F));
    c
      ..drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: m.translate(0, 0.6), width: 8.4, height: 5.6), const Radius.circular(1.2)), bahn)
      ..drawRect(Rect.fromLTWH(m.dx - 3.2, m.dy - 1.2, 2.4, 2), pen.fill(const Color(0xFFF0CE4C)))
      ..drawRect(Rect.fromLTWH(m.dx + 0.8, m.dy - 1.2, 2.4, 2), pen.fill(const Color(0xFFF0CE4C)))
      ..drawLine(m.translate(-2, -4.4), m.translate(2, -4.4), pen.stroke(const Color(0xFF2C5E3F), 1));
    // Kasten mit dem Fahrplan.
    final k = Rect.fromCenter(center: pen.p(1.0, 0.25, 1.02), width: 9, height: 13);
    c
      ..drawRect(k.inflate(1), pen.fill(_eisen))
      ..drawRect(k, pen.fill(const Color(0xFFE9E1CC)));
    for (var i = 0; i < 5; i++) {
      c.drawLine(k.topLeft + Offset(1.6, 2.4 + i * 2.2), k.topLeft + Offset(7.2 - i % 2 * 1.6, 2.4 + i * 2.2), pen.stroke(const Color(0x99555048), 0.7));
    }
  }

  /// Zeitungskiosk: grüner Holzbau mit offener Klappe und bunten Heften.
  void _kiosk(IsoPen pen, Rng rng) {
    final c = pen.c;
    final gruen = mix(const Color(0xFF2F5D4C), pal.fog, 0.08);
    pen.oval(0.54, 0.56, 0, 0.62, pen.fill(withAlpha(_schwarz, 0.34)));
    pen.box(0.04, 0.06, 0.96, 0.94, 0, 1.24, gruen);
    pen.onFront(0.94, () {
      final offen = const Rect.fromLTRB(0.14, 0.52, 0.86, 1.06);
      c
        ..drawRect(offen.inflate(0.03), Paint()..color = shade(gruen, 0.25))
        ..drawRect(offen, Paint()..shader = Gradient.linear(offen.topLeft, offen.bottomLeft, const [Color(0xFFD9964A), Color(0xFFFFE2A8)]));
      const farben = [Color(0xFFB8453A), Color(0xFF2E5F7E), Color(0xFFE0B24A), Color(0xFF6C8F5A), Color(0xFFE4D6B4), Color(0xFF7A4B80)];
      for (var i = 0; i < 6; i++) {
        c.drawRect(Rect.fromLTWH(0.17 + i * 0.112, 0.54, 0.09, 0.17), Paint()..color = farben[rng.nextInt(farben.length)]);
        c.drawRect(Rect.fromLTWH(0.17 + i * 0.112, 0.12 + (i % 2) * 0.02, 0.09, 0.15), Paint()..color = farben[(i + 2) % farben.length]);
      }
    });
    pen.onSide(pen.sideU(0.04, 0.96), () {
      for (var i = 0; i < 4; i++) {
        c.drawRect(Rect.fromLTWH(0.18 + i * 0.17, 0.5, 0.13, 0.4), Paint()..color = shade(const [Color(0xFFE4D6B4), Color(0xFFB8453A), Color(0xFF2E5F7E), Color(0xFFE0B24A)][i], -0.3));
      }
    });
    pen.box(-0.02, 0.9, 1.02, 1.06, 0.46, 0.51, shade(gruen, 0.2));
    // Klappe über der Öffnung und Dach mit kleiner Spitze.
    pen.poly([pen.p(0.08, 0.94, 1.12), pen.p(0.92, 0.94, 1.12), pen.p(0.92, 1.3, 1.02), pen.p(0.08, 1.3, 1.02)], pen.fill(shade(gruen, 0.12)));
    pen.box(-0.06, -0.04, 1.06, 1.04, 1.24, 1.32, shade(gruen, -0.1));
    final s = pen.p(0.5, 0.5, 1.78);
    for (final (a, b, t) in [((-0.06, 1.04), (1.06, 1.04), 0.1), pen.east ? ((-0.06, -0.04), (-0.06, 1.04), -0.2) : ((1.06, 1.04), (1.06, -0.04), -0.2)]) {
      pen.poly([pen.p(a.$1, a.$2, 1.32), pen.p(b.$1, b.$2, 1.32), s], pen.fill(shade(gruen, t)));
    }
    c.drawCircle(s, 2.4, pen.fill(const Color(0xFFC7A24E)));
  }

  /// Karren mit Büchern, zwei große Räder.
  void _karren(IsoPen pen, Rng rng) {
    final c = pen.c;
    const holz = Color(0xFF7A5636);
    pen.oval(0.5, 0.58, 0, 0.48, pen.fill(withAlpha(_schwarz, 0.3)));
    pen.box(0.02, 0.2, 0.98, 0.8, 0.32, 0.56, holz);
    const farben = [Color(0xFF7A2E33), Color(0xFF2E4C6D), Color(0xFF8A5A24), Color(0xFF2F5D4C), Color(0xFFD9C9A2), Color(0xFF5A4468)];
    for (final v in const [0.32, 0.58]) {
      var u = 0.07;
      while (u < 0.88) {
        final b = 0.035 + rng.nextDouble() * 0.03;
        pen.box(u, v, u + b, v + 0.16, 0.56, 0.7 + rng.nextDouble() * 0.1, farben[rng.nextInt(farben.length)]);
        u += b + 0.006;
      }
    }
    pen.onFront(0.84, () {
      final rad = Paint()
        ..color = const Color(0xFF3A2A1E)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.05;
      for (final u in const [0.24, 0.76]) {
        c.drawCircle(Offset(u, 0.24), 0.22, rad);
        for (var i = 0; i < 4; i++) {
          final a = i * math.pi / 4;
          c.drawLine(Offset(u - math.cos(a) * 0.21, 0.24 - math.sin(a) * 0.21), Offset(u + math.cos(a) * 0.21, 0.24 + math.sin(a) * 0.21), rad..strokeWidth = 0.025);
        }
        rad.strokeWidth = 0.05;
      }
    });
    c.drawLine(pen.p(0.98, 0.5, 0.5), pen.p(1.24, 0.5, 0.66), pen.stroke(holz, 2.4));
  }

  /// Höhe der Lampen für das Licht.
  static const lampenhoehe = 1.66;
}
