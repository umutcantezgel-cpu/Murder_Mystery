import 'dart:math' as math;
import 'dart:ui';

import '../iso_math.dart';
import 'palette.dart';

typedef _Abdruck = ({double x, double y, double winkel, double zeit});

/// Leuchtende Fußspuren der hervorgehobenen Personen in der Rückblende. Im
/// Zeitraffer laufen sie schneller, als das Auge folgt: Die Spur zeigt noch
/// ein paar Sekunden, woher jemand kam.
class Fussspuren {
  static const schritt = 0.44, dauer = 5.0;
  static const _hoechstens = 90;

  final _je = <String, List<_Abdruck>>{};
  final _zuletzt = <String, Offset>{};
  final _links = <String, bool>{};

  /// Person [id] steht zur Zeit [zeit] bei ([x], [y]).
  void merke(String id, double x, double y, double zeit) {
    final hier = Offset(x, y), alt = _zuletzt[id];
    final liste = _je[id] ??= [];
    // Neustart oder Sprung: Die alte Spur gehört nicht mehr dazu.
    if (alt == null || (hier - alt).distance > 4 || (liste.isNotEmpty && zeit < liste.last.zeit)) {
      liste.clear();
      _zuletzt[id] = hier;
      return;
    }
    var von = alt;
    var weg = hier - von;
    while (weg.distance >= schritt) {
      final richtung = weg / weg.distance;
      von += richtung * schritt;
      final links = _links[id] = !(_links[id] ?? false);
      final quer = Offset(-richtung.dy, richtung.dx) * (links ? 0.085 : -0.085);
      liste.add((x: von.dx + quer.dx, y: von.dy + quer.dy, winkel: math.atan2(richtung.dy, richtung.dx), zeit: zeit));
      weg = hier - von;
    }
    _zuletzt[id] = von;
    liste.removeWhere((a) => zeit - a.zeit > dauer);
    if (liste.length > _hoechstens) liste.removeRange(0, liste.length - _hoechstens);
  }

  int anzahl(String id) => _je[id]?.length ?? 0;

  /// Malt alle Spuren in [farbe] auf den Boden (Welt-Bildkoordinaten).
  void male(Canvas c, double zeit, Color farbe) {
    if (_je.values.every((l) => l.isEmpty)) return;
    c.save();
    Iso.applyGround(c);
    final kern = Paint(), schein = Paint();
    for (final liste in _je.values) {
      for (final a in liste) {
        final k = (1 - (zeit - a.zeit) / dauer).clamp(0.0, 1.0);
        if (k <= 0) continue;
        kern.color = withAlpha(mix(farbe, const Color(0xFFFFF1D0), 0.35), 0.85 * k);
        schein.color = withAlpha(farbe, 0.2 * k);
        c.save();
        c.translate(a.x, a.y);
        c.rotate(a.winkel);
        c.drawOval(const Rect.fromLTRB(-0.17, -0.1, 0.17, 0.1), schein);
        // Ballen und Absatz
        c.drawOval(const Rect.fromLTRB(-0.025, -0.05, 0.12, 0.05), kern);
        c.drawOval(const Rect.fromLTRB(-0.115, -0.038, -0.04, 0.038), kern);
        c.restore();
      }
    }
    c.restore();
  }
}
