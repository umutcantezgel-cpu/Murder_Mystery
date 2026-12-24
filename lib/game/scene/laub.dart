import 'dart:math' as math;
import 'dart:ui';

import 'package:mordakte_core/mordakte_core.dart' show Rng;

import 'palette.dart';

/// Herbst (Wetter `laub`): bunte Kronen, Blätter in der Luft und am Boden.
abstract final class Laub {
  /// Kronen, von noch grün bis rot. Jeder Strauch bekommt eine davon.
  static const kronen = [Color(0xFFC8892B), Color(0xFFB35A24), Color(0xFFD0A43A), Color(0xFF9E3F27), Color(0xFF8C8A35), Color(0xFFBF7427)];

  /// Was heruntergefallen ist.
  static const blaetter = [Color(0xFFD79A33), Color(0xFFC2632A), Color(0xFFE0BC55), Color(0xFFA8452B), Color(0xFF9A7A34), Color(0xFF7C5A2E)];

  static Color krone(Rng rng) => kronen[rng.nextInt(kronen.length)];

  /// Für Bäume: Neben Sträuchern, die noch grün sind, leuchten sie alle.
  static Color baumkrone(Rng rng) => const [Color(0xFFC8892B), Color(0xFFB35A24), Color(0xFFD0A43A), Color(0xFF9E3F27)][rng.nextInt(4)];

  /// Ein Blatt mit Spitze, Stiel und einer hellen Hälfte. [l] ist die Länge.
  static void blatt(Canvas c, Offset m, double l, double winkel, Color farbe) {
    c.save();
    c.translate(m.dx, m.dy);
    c.rotate(winkel);
    final b = l * 0.36;
    Path haelfte(double s) => Path()
      ..moveTo(-l * 0.42, 0)
      ..quadraticBezierTo(-l * 0.1, s * b * 1.5, l * 0.5, 0)
      ..close();
    c.drawPath(haelfte(-1), Paint()..color = shade(farbe, 0.14));
    c.drawPath(haelfte(1), Paint()..color = shade(farbe, -0.12));
    c.drawLine(Offset(-l * 0.72, 0), Offset(l * 0.36, 0), Paint()
      ..color = shade(farbe, -0.4)
      ..strokeWidth = l * 0.06
      ..strokeCap = StrokeCap.round);
    c.restore();
  }

  /// Streut [n] Blätter in das Feld [f] (Kacheln auf der Bodenebene).
  static void streue(Canvas c, Rect f, int n, Rng rng, {double deckung = 1}) {
    for (var i = 0; i < n; i++) {
      final m = Offset(f.left + rng.nextDouble() * f.width, f.top + rng.nextDouble() * f.height);
      final l = 0.11 + rng.nextDouble() * 0.08, w = rng.nextDouble() * math.pi * 2;
      final farbe = shade(blaetter[rng.nextInt(blaetter.length)], (rng.nextDouble() - 0.5) * 0.2);
      c.drawOval(Rect.fromCenter(center: m.translate(0.022, 0.03), width: l * 0.95, height: l * 0.6), Paint()..color = Color.fromRGBO(0, 0, 0, 0.22 * deckung));
      blatt(c, m, l, w, withAlpha(farbe, deckung));
    }
  }

  /// Zusammengewehtes Laub, in der Mitte dicht, am Rand einzelne Blätter.
  static void wehe(Canvas c, Offset m, double breit, double tief, Rng rng, {double deckung = 1}) {
    final n = (breit * tief * 190).round().clamp(8, 90);
    c.drawOval(Rect.fromCenter(center: m, width: breit * 0.9, height: tief * 0.9), Paint()..color = Color.fromRGBO(58, 36, 14, 0.34 * deckung));
    for (var i = 0; i < n; i++) {
      final a = rng.nextDouble() * math.pi * 2, r = math.sqrt(rng.nextDouble()) * 0.56;
      blatt(c, m + Offset(math.cos(a) * r * breit, math.sin(a) * r * tief), 0.11 + rng.nextDouble() * 0.08, rng.nextDouble() * math.pi * 2, withAlpha(shade(blaetter[rng.nextInt(blaetter.length)], (rng.nextDouble() - 0.5) * 0.24), deckung));
    }
  }
}
