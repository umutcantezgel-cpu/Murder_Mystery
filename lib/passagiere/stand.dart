import 'dart:math' as math;

import 'beruf.dart';
import 'reise.dart';

/// Was von den Überfahrten bleibt. Liegt als eine Angabe im Spielstand (`MetaStore.passagiere`).
class Passagierstand {
  Passagierstand(this._j, [this._sichern]);
  final Map<String, Object?> _j;
  final void Function(Map<String, Object?>)? _sichern;

  int _zahl(String was) => (_j[was] as num?)?.toInt() ?? 0;

  /// Angefangene und zu Ende gebrachte Überfahrten.
  int get fahrten => _zahl('fahrten');
  int get geschafft => _zahl('geschafft');
  int get einzeln => _zahl('einzeln');

  /// Wen man schon einmal ohne Karte erwischt hat, als Nummern aus der Kartei.
  late final Set<int> kartei = {if (_j['kartei'] case final List l) ...l.whereType<int>()};

  /// Je Route die höchste geschaffte Windstärke, minus eins, wenn man noch nie ankam.
  int wind(Route r) => switch (_j['wind']) { final Map m => (m[r.name] as num?)?.toInt() ?? -1, _ => -1 };
  bool angekommen(Route r) => wind(r) >= 0;

  /// Eine Route öffnet sich, sobald man auf der davor angekommen ist.
  bool offen(Route r) => r.index == 0 || angekommen(Route.values[r.index - 1]) || angekommen(r);
  int hoechsterWind(Route r) => math.min(12, wind(r) + 1);

  /// Jede Fahrt bringt einen neuen Beruf an Bord, eine geschaffte zwei.
  int get berufe => math.min(Beruf.values.length, Beruf.anfangs + fahrten + geschafft);

  /// Seiten aus dem Logbuch, je geschaffter Überfahrt eine.
  static const seiten = 12;
  int get logbuch => math.min(seiten, geschafft);
  int get gelesen => _zahl('gelesen');

  Reise? get reise {
    if (_j['reise'] case final Map m) {
      try {
        return Reise.aus(m);
      } on Object {
        return null;
      }
    }
    return null;
  }

  /// Sterne je Tag, Schlüssel wie `2026-01-31`.
  int? tag(String tag) => switch (_j['tage']) { final Map m => (m[tag] as num?)?.toInt(), _ => null };
  int get tage => switch (_j['tage']) { final Map m => m.length, _ => 0 };

  int get sterne => kartei.length + [for (final r in Route.values) 3 * (wind(r) + 1)].fold(0, (a, b) => a + b);

  void _setze(Map<String, Object?> neu) => _sichern?.call({..._j, ...neu}..removeWhere((_, v) => v == null));

  void merkeReise(Reise? r) => _setze({'reise': r?.toJson()});
  void merkeGelesen(int seiten) => _setze({'gelesen': math.max(gelesen, seiten)});
  void merkeGefunden(int person) {
    if (!kartei.contains(person)) _setze({'kartei': [...kartei, person]});
  }

  /// Die Überfahrt ist vorbei, angekommen oder in der Kombüse.
  void merkeEnde(Reise r, {required bool geschafft}) => _setze({
    'reise': null,
    'fahrten': fahrten + 1,
    if (geschafft) 'geschafft': this.geschafft + 1,
    if (geschafft) 'wind': {for (final x in Route.values) if (angekommen(x)) x.name: wind(x), r.route.name: math.max(wind(r.route), r.wind)},
  });

  void merkeEinzeln() => _setze({'einzeln': einzeln + 1});
  void merkeTag(String tag, int sterne) {
    final alle = {if (_j['tage'] case final Map m) ...m.cast<String, Object?>()}..[tag] = math.max(this.tag(tag) ?? 0, sterne);
    // Mehr als ein Jahr muss niemand mit sich herumtragen.
    final schluessel = alle.keys.toList()..sort();
    _setze({'tage': {for (final k in schluessel.skip(math.max(0, schluessel.length - 400))) k: alle[k]}});
  }
}
