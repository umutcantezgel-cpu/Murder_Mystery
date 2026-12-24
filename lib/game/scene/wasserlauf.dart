import 'dart:math' as math;
import 'dart:ui';

import 'package:mordakte_core/mordakte_core.dart';

import 'palette.dart';

/// Ein Bach aus Kacheln, die aneinanderstoßen, auch über Eck. Er liegt flach im
/// Bodenbild und bleibt begehbar: Man watet nicht, man tritt hinein.
class Wasserlauf {
  Wasserlauf._(this._kacheln, this._strecken);

  final Set<Pt> _kacheln;
  final List<(Offset, Offset)> _strecken;

  static const gestalt = 'wasserlauf';

  /// Der Lauf in [tiles]; `null`, wenn dort kein Wasser fließt.
  static Wasserlauf? aus(Iterable<PropDef> props, Set<Pt> tiles) {
    final k = {
      for (final p in props)
        if (p.gestalt == gestalt && tiles.contains(Pt(p.x, p.y))) Pt(p.x, p.y),
    };
    if (k.isEmpty) return null;
    final strecken = <(Offset, Offset)>[];
    Offset mitte(Pt t) => Offset(t.x + 0.5 + math.sin(t.x * 2.1 + t.y * 1.7) * 0.1, t.y + 0.5 + math.cos(t.x * 1.3 - t.y * 2.3) * 0.1);
    for (final t in k) {
      final nachbarn = [
        for (final (dx, dy) in const [(1, 0), (0, 1), (-1, 0), (0, -1), (1, 1), (-1, 1), (1, -1), (-1, -1)])
          if (k.contains(Pt(t.x + dx, t.y + dy))) Offset(dx.toDouble(), dy.toDouble()),
      ];
      for (final n in nachbarn) {
        if (n.dy > 0 || n.dy == 0 && n.dx > 0) strecken.add((mitte(t), mitte(Pt(t.x + n.dx.toInt(), t.y + n.dy.toInt()))));
      }
      // Am Ende läuft das Wasser bis an die Mauer.
      if (nachbarn.length == 1 && nachbarn.first.dx * nachbarn.first.dy == 0) strecken.add((mitte(t), mitte(t) - nachbarn.first * 0.55));
    }
    return Wasserlauf._(k, strecken);
  }

  bool enthaelt(int x, int y) => _kacheln.contains(Pt(x, y));

  /// Zeichnet den Lauf in das Bodenbild (Canvas auf der Bodenebene).
  void boden(Canvas c, ScenePalette pal, Rng rng) {
    final weg = Path();
    for (final (a, b) in _strecken) {
      weg
        ..moveTo(a.dx, a.dy)
        ..lineTo(b.dx, b.dy);
    }
    void zug(Color f, double breit) => c.drawPath(
          weg,
          Paint()
            ..color = f
            ..style = PaintingStyle.stroke
            ..strokeWidth = breit
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round,
        );
    zug(const Color(0x40000000), 0.98);
    zug(const Color(0xFF332F28), 0.84);
    zug(const Color(0xFF26414A), 0.7);
    zug(const Color(0xFF2F5560), 0.46);
    // Helle Fäden zeigen, wohin es fließt.
    for (final (a, b) in _strecken) {
      final r = b - a, n = Offset(-r.dy, r.dx) / math.max(0.01, r.distance);
      for (var i = 0; i < 4; i++) {
        final t = rng.nextDouble() * 0.7, q = (rng.nextDouble() - 0.5) * 0.44;
        final s = a + r * t + n * q;
        c.drawLine(
          s,
          s + r * (0.14 + rng.nextDouble() * 0.2),
          Paint()
            ..color = withAlpha(const Color(0xFFB9DCE0), 0.18 + rng.nextDouble() * 0.3)
            ..strokeWidth = 0.022
            ..strokeCap = StrokeCap.round,
        );
      }
      // Kiesel am Ufer.
      for (var i = 0; i < 5; i++) {
        final seite = rng.chance(0.5) ? 1.0 : -1.0, s = a + r * rng.nextDouble() + n * seite * (0.36 + rng.nextDouble() * 0.12);
        final g = 0.035 + rng.nextDouble() * 0.05, f = shade(const Color(0xFF7C7870), (rng.nextDouble() - 0.5) * 0.4);
        c.drawOval(Rect.fromCenter(center: s + const Offset(0.02, 0.02), width: g * 2.2, height: g * 1.8), Paint()..color = const Color(0x66000000));
        c.drawOval(Rect.fromCenter(center: s, width: g * 2.1, height: g * 1.7), Paint()..color = f);
      }
    }
  }
}
