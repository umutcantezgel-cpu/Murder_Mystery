import 'dart:math' as math;

import 'package:mordakte_core/mordakte_core.dart' show TileGrid;

import 'klang.dart';

/// Wo eine Klangquelle für das Ohr der eigenen Figur steht: [laut] 0..1,
/// [lage] von −1 (links) bis 1 (rechts).
typedef Ortsklang = ({double laut, double lage});

/// Klänge mit Ort: Der Kamin knistert, die Standuhr tickt, das Neonschild
/// summt, lauter je näher die eigene Figur steht und gedämpft durch Wände. Im
/// Haus tritt zugleich zurück, was draußen rauscht.
///
/// Die Karte ruft nur [hoere]; verschwindet sie, endet alles mit ihrer
/// Atmosphäre ([Klang.atmosphaereSpielen] mit `null`).
class Klangquellen {
  Klangquellen._();
  static final Klangquellen instanz = Klangquellen._();

  /// Gegenstand der Karte → Schleife (`assets/klang/musik/<name>.ogg`). Der
  /// Kamin im Schloss (`party_kamin`) ist kalt und schweigt.
  static const dinge = {
    'fireplace': 'quelle_kamin',
    'clock': 'quelle_standuhr',
    'tv': 'quelle_fernseher',
    'neon_sign': 'quelle_neon',
    'fridge': 'quelle_kuehlung',
    'vending': 'quelle_kuehlung',
    'stove': 'quelle_herd',
    'party_herd': 'quelle_herd',
    'party_teekocher': 'quelle_herd',
    'sink': 'quelle_hahn',
    'party_brunnen': 'quelle_brunnen',
  };

  /// Ab dieser Entfernung (Kacheln) ist nichts mehr zu hören.
  static const reichweite = 7.5;

  /// Was hinter einer Wand noch ankommt.
  static const hinterWand = 0.28;

  /// Was vom Wetter im Haus noch ankommt.
  static const imHaus = 0.45;

  static const _abstand = 0.2;
  double _seit = _abstand;
  TileGrid? _karte;
  List<(String, double, double)> _orte = const [];

  /// Einmal je Bild mit dem Ort der eigenen Figur; rechnet fünfmal je Sekunde.
  void hoere(TileGrid? karte, double x, double y, double dt) {
    _seit += dt;
    if (karte == null || _seit < _abstand && identical(karte, _karte)) return;
    _seit = 0;
    if (!identical(karte, _karte)) {
      _karte = karte;
      _orte = orte(karte);
    }
    Klang.instanz.ortsklaenge(anStelle(karte, _orte, x, y), draussen: karte.roomAtPos(x, y)?.outdoor ?? true);
  }

  /// Alle klingenden Dinge von [karte] mit ihrer Mitte.
  static List<(String, double, double)> orte(TileGrid karte) => [
        for (final p in karte.map.props)
          if (dinge[p.type] case final name?) (name, p.x + 0.5, p.y + 0.5),
      ];

  /// Je Schleife die lauteste Quelle an der Stelle ([x], [y]). Gleiche Dinge
  /// klingen nie doppelt, sonst löschten sie sich gegenseitig aus.
  static Map<String, Ortsklang> anStelle(TileGrid karte, List<(String, double, double)> orte, double x, double y) {
    final erg = <String, Ortsklang>{};
    for (final (name, qx, qy) in orte) {
      final dx = qx - x, dy = qy - y, weg = math.sqrt(dx * dx + dy * dy);
      if (weg >= reichweite) continue;
      // Nah fast gleich laut, danach fällt es wie im Raum ab und endet weich.
      final rest = 1 - weg / reichweite;
      var laut = rest * math.min(1, 2.2 / (0.9 + weg));
      if (!karte.lineOfSight(x, y, qx, qy)) laut *= hinterWand;
      if (laut < 0.02 || laut <= (erg[name]?.laut ?? 0)) continue;
      // Rechts auf dem Schirm liegt, was nach x wächst und nach y fällt.
      erg[name] = (laut: laut, lage: ((dx - dy) / 7).clamp(-0.7, 0.7));
    }
    return erg;
  }
}
