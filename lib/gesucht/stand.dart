import 'spiel.dart';

/// Was von „Gesucht!“ bleibt: Bestleistungen, schon gesehene Begriffe und wie zuletzt gespielt wurde. Liegt als eine Angabe
/// im Spielstand (`MetaStore.gesucht`).
class Gesuchtstand {
  Gesuchtstand(this._j, [this._sichern]);

  final Map<String, Object?> _j;
  final void Function(Map<String, Object?>)? _sichern;

  static Map<String, Object?> _fach(Object? v) => v is Map ? v.cast() : const {};
  static List<T> _liste<T>(Object? v) => v is List ? [...v.whereType<T>()] : <T>[];

  /// Die meisten Treffer in einer Runde dieses Fachs, je Dauer. Null: noch nie gespielt.
  int? bestes(String fach, int sekunden) => _fach(_j['bestes'])['$fach.$sekunden'] as int?;

  Set<int> gesehen(String fach) => _liste<int>(_fach(_j['gesehen'])[fach]).toSet();

  int get spiele => _j['spiele'] as int? ?? 0;

  /// An so vielen Tagen wurde bis zum Schluss gespielt, drei Sterne für jeden.
  Set<String> get tage => _liste<String>(_j['tage']).toSet();
  int get sterne => tage.length * 3;

  List<int> get banden => _liste<int>(_j['banden']);
  Set<String> get faecher => _liste<String>(_j['faecher']).toSet();
  int get sekunden => switch (_j['sekunden']) { final int s when Gesuchtspiel.zeiten.contains(s) => s, _ => 60 };
  int get durchgaenge => switch (_j['durchgaenge']) { final int n when Gesuchtspiel.runden.contains(n) => n, _ => 2 };
  bool get auftraege => _j['auftraege'] as bool? ?? true;

  void merkeWahl({required List<int> banden, required Set<String> faecher, required int sekunden, required int durchgaenge, required bool auftraege}) =>
      _sichern?.call({..._j, 'banden': banden, 'faecher': [...faecher], 'sekunden': sekunden, 'durchgaenge': durchgaenge, 'auftraege': auftraege});

  /// Eine Runde ist eingetragen. Kennt man ein Fach ganz, fängt es von vorn an.
  void merkeRunde(Beute b, int sekunden) {
    final fach = b.fach, neu = {...gesehen(fach.id), for (final t in b.treffer) t.nr}, best = bestes(fach.id, sekunden) ?? 0;
    _sichern?.call({
      ..._j,
      'gesehen': {..._fach(_j['gesehen']), fach.id: neu.length >= fach.begriffe.length ? const <int>[] : [...neu]},
      if (b.richtige > best) 'bestes': {..._fach(_j['bestes']), '${fach.id}.$sekunden': b.richtige},
    });
  }

  void merkeEnde(String tag) => _sichern?.call({..._j, 'spiele': spiele + 1, 'tage': [...{...tage, tag}]});
}
