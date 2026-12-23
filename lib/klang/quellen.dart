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

  /// Räume, in denen selbst etwas läuft, auch wenn kein Gegenstand dafür auf
  /// der Karte steht. Es klingt aus ihrer Mitte.
  static const raeume = {'generatorzelt': 'quelle_generator', 'funkzelt': 'quelle_funk'};

  /// Räume, die anders klingen als das Haus um sie herum: Unter der Erde
  /// verstummt das Lager, in der Regie brummen die Röhren. Raum der Karte →
  /// Atmosphäre.
  static const raumklang = {
    'grabkammer': 'atmo_grab',
    'vorkammer': 'atmo_grab',
    'regie': 'atmo_regie',
    'tonkabine': 'atmo_regie',
    'innenhof': 'atmo_wind',
    'gangway': 'atmo_wind',
    'platform': 'atmo_wind',
    'cellar': 'atmo_keller',
    'speisekammer': 'atmo_keller',
    'kamin_gewoelbe': 'atmo_keller',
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

  /// Raum, in dem die Figur steht, und seit wie vielen Rechnungen. Wer nur in
  /// der Tür steht, hört noch den alten.
  String? _raum;
  int _treu = 0;

  /// Einmal je Bild mit dem Ort der eigenen Figur; rechnet fünfmal je Sekunde.
  void hoere(TileGrid? karte, double x, double y, double dt) {
    _seit += dt;
    if (karte == null || _seit < _abstand && identical(karte, _karte)) return;
    _seit = 0;
    if (!identical(karte, _karte)) {
      _karte = karte;
      _orte = orte(karte);
      _raum = null;
      _treu = 0;
    }
    final raum = karte.roomAtPos(x, y);
    if (raum != null) {
      _treu = raum.id == _raum ? _treu + 1 : 0;
      _raum = raum.id;
      if (_treu == 2) Klang.instanz.raumAtmosphaere(raumklang[_raum]);
    }
    Klang.instanz.ortsklaenge(anStelle(karte, _orte, x, y), draussen: raum?.outdoor ?? true);
  }

  /// Alle klingenden Dinge und Räume von [karte] mit ihrer Mitte.
  static List<(String, double, double)> orte(TileGrid karte) => [
        for (final p in karte.map.props)
          if (dinge[p.type] case final name?) (name, p.x + 0.5, p.y + 0.5),
        for (final r in karte.map.rooms)
          if (raeume[r.id] case final name?) (name, r.x + r.w / 2, r.y + r.h / 2),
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
