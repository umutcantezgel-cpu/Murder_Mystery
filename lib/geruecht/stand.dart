/// Wie oft „Das Gerücht“ bis zum Ende gespielt wurde. Liegt als eine Angabe im Spielstand (`MetaStore.geruecht`).
class Geruechtstand {
  Geruechtstand(this._j, [this._sichern]);

  final Map<String, Object?> _j;
  final void Function(Map<String, Object?>)? _sichern;

  int get spiele => _j['spiele'] as int? ?? 0;

  /// An so vielen Tagen wurde bis zum Schluss gespielt.
  Set<String> get tage => {if (_j['tage'] case final List l) ...l.whereType<String>()};

  /// Drei Sterne für jeden Tag, an dem ein Spiel bis zum Ende ging.
  int get sterne => tage.length * 3;

  void merkeEnde(String tag) => _sichern?.call({..._j, 'spiele': spiele + 1, 'tage': [...{...tage, tag}]});
}
