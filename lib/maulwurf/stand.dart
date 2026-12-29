/// Was von „Maulwurf im Haus“ bleibt. Liegt als eine Angabe im Spielstand (`MetaStore.maulwurf`).
class Maulwurfstand {
  Maulwurfstand(this._j, [this._sichern]);

  final Map<String, Object?> _j;
  final void Function(Map<String, Object?>)? _sichern;

  int get spiele => _j['spiele'] as int? ?? 0;

  /// So oft ging es für die Laterne gut aus.
  int get laterne => _j['laterne'] as int? ?? 0;
  int get stufe => (_j['stufe'] as int? ?? 0).clamp(0, 2);
  Set<String> _texte(String was) => {if (_j[was] case final List l) ...l.whereType<String>()};

  /// An diesen Tagen wurde bis zum Schluss gespielt.
  Set<String> get tage => _texte('tage');

  /// Drei Sterne für jeden Tag, an dem ein Spiel bis zum Ende ging.
  int get sterne => tage.length * 3;

  /// Kennungen der Orte, die schon dran waren. Sind zu wenige übrig, geht es von vorn los.
  Set<String> get orte => _texte('orte');

  /// Ein Spiel beginnt: an diesen Orten, auf dieser Stufe.
  void merkeStart(Iterable<String> neu, int stufe, {required bool vonVorn}) => _sichern?.call({..._j, 'stufe': stufe, 'orte': [...{if (!vonVorn) ...orte, ...neu}]});
  void merkeEnde(String tag, {required bool laterne}) => _sichern?.call({..._j, 'spiele': spiele + 1, 'laterne': this.laterne + (laterne ? 1 : 0), 'tage': [...{...tage, tag}]});
}
