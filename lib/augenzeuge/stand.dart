import 'dart:math' as math;

import 'fahrt.dart';

/// Was jemand am Bahnübergang geschafft hat. Liegt als eine Angabe im Spielstand (`MetaStore.augenzeuge`).
class Augenzeugenstand {
  Augenzeugenstand(this._j, [this._sichern]);

  final Map<String, Object?> _j;
  final void Function(Map<String, Object?>)? _sichern;

  static Map<String, int> _zahlen(Object? v) => {
    if (v is Map)
      for (final e in v.entries)
        if (e.value case final num n) '${e.key}': n.toInt().clamp(0, Fahrt.hoechstens),
  };

  late final Map<String, int> _beste = _zahlen(_j['beste']), _tage = _zahlen(_j['tage']);

  /// Meiste Punkte mit diesem Zug.
  int? beste(Zugart z) => _beste[z.name];

  /// Punkte im Zug des Tages.
  int? tag(String tag) => _tage[tag];
  int get tage => _tage.length;

  /// Gemeinsame Spiele bis zum Schluss.
  int get spiele => (_j['spiele'] as num?)?.toInt() ?? 0;

  /// Welche Vorgaben am Tisch schon dran waren.
  List<int> get gehabt => [if (_j['gehabt'] case final List l) ...l.whereType<int>()];

  int get sterne => [..._beste.values, ..._tage.values].fold(0, (n, p) => n + Fahrt.sterneFuer(p));

  void merkeFahrt(Zugart z, int punkte) => _sichern?.call({..._j, 'beste': {..._beste, z.name: math.max(_beste[z.name] ?? 0, punkte)}});

  /// Der Zug des Tages fährt nur einmal: Das erste Ergebnis gilt.
  void merkeTag(String tag, int punkte) => _sichern?.call({..._j, 'tage': {..._tage, tag: _tage[tag] ?? punkte}});

  void merkeGehabt(Iterable<int> was) => _sichern?.call({..._j, 'gehabt': [...was]});
  void merkeSpiel() => _sichern?.call({..._j, 'spiele': spiele + 1});
}
