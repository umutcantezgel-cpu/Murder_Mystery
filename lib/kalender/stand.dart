import 'dart:math' as math;

/// Was vom Abreißkalender bleibt. Liegt als eine Angabe im Spielstand (`MetaStore.kalender`).
class Kalenderstand {
  Kalenderstand(this._j, [this._sichern]);

  Map<String, Object?> _j;
  final void Function(Map<String, Object?>)? _sichern;

  /// So viele Blätter sind abgerissen. Auf jeder Rückseite steht das nächste Fundstück.
  int get blaetter => (_j['blaetter'] as num?)?.toInt() ?? 0;

  /// Der Tag, dessen Blatt zuletzt abgerissen wurde (`2027-01-31`).
  String? get zuletzt => _j['zuletzt'] as String?;

  /// Der Tag, der beim letzten Besuch oben hing. Fehlen seitdem Tage, blättert der Kalender nach.
  String? get gesehen => _j['gesehen'] as String?;

  /// Antworten zu den Fundstücken: Nummer → gewählte Person (0 bis 2).
  Map<int, int> get _antworten => {
    if (_j['antworten'] case final Map m)
      for (final e in m.entries)
        if ((int.tryParse('${e.key}'), e.value) case (final nr?, final num wahl)) nr: wahl.toInt(),
  };
  int? antwort(int fund) => _antworten[fund];

  /// Fundstücke, die gleich bei der richtigen Person landeten.
  Set<int> get richtig => {if (_j['richtig'] case final List l) ...l.whereType<int>()};

  /// Bilanz für die Sterne: eins je Blatt, eins je richtige Person.
  int get sterne => blaetter + richtig.length;

  void _setze(Map<String, Object?> neu) => _sichern?.call(_j = {..._j, ...neu});

  void merkeGesehen(String tag) {
    if (gesehen != tag) _setze({'gesehen': tag});
  }

  void merkeAbgerissen(String tag) {
    if (zuletzt != tag) _setze({'zuletzt': tag, 'gesehen': tag, 'blaetter': blaetter + 1});
  }

  /// Die erste Antwort gilt.
  void merkeAntwort(int fund, int wahl, {required bool stimmt}) {
    final da = _antworten;
    if (da.containsKey(fund)) return;
    _setze({
      'antworten': {for (final e in da.entries) '${e.key}': e.value, '$fund': wahl},
      if (stimmt) 'richtig': [...richtig, fund],
    });
  }

  /// Welches Fundstück auf der Rückseite des zuletzt abgerissenen Blattes steht. Nach dem letzten geht es von vorn los.
  int? fund(int alle) => blaetter == 0 ? null : (blaetter - 1) % alle;

  /// So viele Fundstücke stehen schon in Kolbs Regal.
  int gesammelt(int alle) => math.min(blaetter, alle);
}
