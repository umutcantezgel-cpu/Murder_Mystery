import '../handgriffe/handgriff.dart';
import '../ui/widgets/portrait.dart' show PortraitStimmung;

/// Was jemand sofort auf eine Frage der Befragung erwidert, und mit welcher Miene. Nur Ton, nie
/// eine Tatsache: Was zählt, steht in den Karten der Antwort.
typedef Erwiderung = ({String text, PortraitStimmung miene});

/// Die Stellen einer Akte, die man selbst absuchen kann, statt zu würfeln
/// (`content/handgriffe/<akte>.json`). Je Suche der Entscheidungen und je
/// Abstecher eine oder mehrere Szenen für die Handgriffe.
///
/// Was in einer Szene liegt, hängt am Fallverlauf: Ein Ding mit `fakt` gibt es
/// nur, wenn dieser Fakt im gespielten Verlauf entsteht, eines mit `ohne` (ein
/// Fakt oder eine Liste) nur, wenn keiner davon entsteht. So zeigt die Szene nie etwas anderes als die Fundkarte.
class Handarbeit {
  const Handarbeit(this._stellen, [this._erwiderungen = const {}]);

  factory Handarbeit.ausJson(Map<String, Object?> json) => Handarbeit(_listen(json['stellen']), {
    for (final MapEntry(:key, :value) in _listen(json['nachfragen']).entries)
      key: [for (final e in value) (text: e.text('text'), miene: PortraitStimmung.values.byName(e.text('miene')))],
  });

  static Map<String, List<Map<String, Object?>>> _listen(Object? json) => {
    if (json is Map)
      for (final MapEntry(:key, :value) in json.cast<String, Object?>().entries) key: [for (final s in value! as List) (s as Map).cast<String, Object?>()],
  };

  final Map<String, List<Map<String, Object?>>> _stellen;
  final Map<String, List<Erwiderung>> _erwiderungen;

  /// Je Frage der Befragung [befragung] (`bf_<rolle>_<runde>`) die Erwiderung, in der Reihenfolge
  /// der Fragen; leer, wenn die Akte keine hat.
  List<Erwiderung> erwiderungen(String befragung) => _erwiderungen[befragung] ?? const [];

  /// Kennungen aller Stellen: Optionen und Abstecher.
  Iterable<String> get stellen => _stellen.keys;

  /// Die rohen Szenen einer Stelle, wie sie in der Datei stehen.
  List<Map<String, Object?>> roh(String stelle) => _stellen[stelle] ?? const [];

  /// Die Szenen zu [stelle] im gespielten Verlauf; leer, wenn man dort nur
  /// würfeln kann. [gibtEs] sagt, welche Fakten es gibt.
  List<Map<String, Object?>> szenen(String stelle, bool Function(String fakt) gibtEs) => [
    for (final s in roh(stelle))
      if (_da(s, gibtEs))
        {
          ...s,
          'kurz': true,
          for (final feld in const ['funde', 'dinge'])
            if (s[feld] is List) feld: [for (final d in s.liste(feld)) if (_da(d, gibtEs)) d],
        },
  ];

  static bool _da(Map<String, Object?> j, bool Function(String fakt) gibtEs) {
    final fakt = j['fakt'];
    return (fakt is! String || gibtEs(fakt)) && !ohne(j).any(gibtEs);
  }

  /// Die Fakten im Feld `ohne`.
  static List<String> ohne(Map<String, Object?> j) => switch (j['ohne']) {
    final String f => [f],
    final List l => l.cast<String>(),
    _ => const [],
  };
}
