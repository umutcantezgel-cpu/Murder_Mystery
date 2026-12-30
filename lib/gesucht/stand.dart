import 'hut.dart';
import 'spiel.dart';
import 'vorrat.dart' show Fach;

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

  // --- Der Hut ---

  /// Eigene Zettel von früher, die neuesten zuletzt. Bleiben auf dem Gerät.
  List<String> get eigene => _liste<String>(_j['eigene']);
  static const schublade = 300;

  /// Ab so vielen eigenen Zetteln gibt es sie auch im gewöhnlichen Spiel als Fach.
  static const reichtFuerFach = 12;

  /// Zettel, die schon im Hut liegen, bevor es losgeht.
  List<Zettel> get hut => Hutspiel.zettelAus(_j['hut']);

  /// Der angefangene Abend mit dem Hut.
  Object? get hutlauf => _j['hutlauf'];
  bool get zugabe => _j['zugabe'] == true;
  int get huete => _j['huete'] as int? ?? 0;

  void merkeHut(List<Zettel> zettel) => _sichern?.call({
    ..._j,
    'hut': [for (final z in zettel) [z.text, z.eigen ? 1 : 0]],
  });

  /// Es geht los: Eigene Zettel wandern in die Schublade, jeder nur einmal.
  void merkeHutstart(Hutspiel s) {
    final kennt = {for (final t in eigene) Hutspiel.schluessel(t)}, neu = [for (final z in s.zettel) if (z.eigen && kennt.add(Hutspiel.schluessel(z.text))) z.text], alle = [...eigene, ...neu];
    _sichern?.call({
      ..._j,
      'eigene': alle.length > schublade ? alle.sublist(alle.length - schublade) : alle,
      // Fallen vorn welche heraus, stimmen die Nummern der gesehenen nicht mehr.
      if (alle.length > schublade) 'gesehen': {..._fach(_j['gesehen'])}..remove('eigene'),
      'hut': const <Object?>[],
      'hutlauf': s.toJson(),
      'banden': s.banden,
      'sekunden': s.sekunden,
      'zugabe': s.zugabe,
    });
  }

  void merkeHutlauf(Hutspiel s) => _sichern?.call({..._j, 'hutlauf': s.toJson()});
  void merkeHutende(String tag) => _sichern?.call({..._j, 'huete': huete + 1, 'spiele': spiele + 1, 'tage': [...{...tage, tag}]}..remove('hutlauf'));
  void wirfHutWeg() => _sichern?.call({..._j}..remove('hutlauf'));
  void wirfZettelWeg(String text) => _sichern?.call({
    ..._j,
    'eigene': [...eigene]..remove(text),
    'gesehen': {..._fach(_j['gesehen'])}..remove('eigene'),
  });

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

  /// Was am eigenen Gerät mitgelesen wurde, kommt so bald nicht wieder. Bestleistungen gibt es dafür nicht.
  void merkeGesehen(Fach fach, Iterable<int> nr) {
    final neu = {...gesehen(fach.id), ...nr};
    _sichern?.call({
      ..._j,
      'gesehen': {..._fach(_j['gesehen']), fach.id: neu.length >= fach.begriffe.length ? const <int>[] : [...neu]},
    });
  }

  void merkeEnde(String tag) => _sichern?.call({..._j, 'spiele': spiele + 1, 'tage': [...{...tage, tag}]});
}
