import 'dart:math' as math;

/// Was jemand in der Zeitung gelöst hat. Liegt als eine Angabe im Spielstand (`MetaStore.zeitung`).
class Zeitungsstand {
  Zeitungsstand(Map<String, Object?> j, [this._sichern]) : _j = {...j};

  final Map<String, Object?> _j;
  final void Function(Map<String, Object?>)? _sichern;

  /// Je Tag: Güte und Sekunden für Kreuzworträtsel und Bild. Null heißt offen.
  late final Map<String, List<int>> _tage = {
    if (_j['tage'] case final Map m)
      for (final e in m.entries)
        if (e.value case final List l when l.length == 4 && l.every((x) => x is num)) '${e.key}': [for (final x in l) (x as num).toInt()],
  };

  /// Angefangene Kreuzworträtsel: `2026-12-24.de` und was dasteht. Nach zwei Wochen verfällt der Entwurf.
  late final Map<String, (String buchstaben, int hilfen, int sekunden)> _entwurf = {
    if (_j['entwurf'] case final Map m)
      for (final e in m.entries)
        if (e.value case [final String b, final num h, final num s]) '${e.key}': (b, h.toInt(), s.toInt()),
  };

  /// Ausgeschnittene Kleinanzeigen, die jüngste zuletzt.
  late final List<int> schnipsel = [if (_j['schnipsel'] case final List l) for (final n in l) if (n is num) n.toInt()];

  void schneideAus(int nr) {
    if (schnipsel.contains(nr)) return;
    schnipsel.add(nr);
    _merke();
  }

  /// Zu dieser Stunde klopft die Zeitung an; `null`, wenn sie still sein soll.
  int? get klopftUm => switch (_j['klopft']) { final num s when s >= 0 && s < 24 => s.toInt(), _ => null };
  set klopftUm(int? stunde) {
    _j['klopft'] = stunde;
    _merke();
  }

  void _merke() => _sichern?.call({
    'klopft': ?klopftUm,
    'tage': _tage,
    'schnipsel': schnipsel,
    'entwurf': {for (final e in _entwurf.entries) e.key: [e.value.$1, e.value.$2, e.value.$3]},
  });

  int kreuzwort(String tag) => _tage[tag]?[0] ?? 0;
  int bild(String tag) => _tage[tag]?[2] ?? 0;
  int sekundenKreuzwort(String tag) => _tage[tag]?[1] ?? 0;
  int sekundenBild(String tag) => _tage[tag]?[3] ?? 0;
  bool gelesen(String tag) => kreuzwort(tag) > 0 && bild(tag) > 0;
  int get ganzGelesen => _tage.keys.where(gelesen).length;

  (String buchstaben, int hilfen, int sekunden) entwurf(String tag, String sprache) => _entwurf['$tag.$sprache'] ?? ('', 0, 0);

  void merkeEntwurf(String tag, String sprache, String buchstaben, int hilfen, int sekunden) {
    _entwurf['$tag.$sprache'] = (buchstaben, hilfen, sekunden);
    if (_entwurf.length > 14) _entwurf.remove((_entwurf.keys.toList()..sort()).first);
    _merke();
  }

  void merkeKreuzwort(String tag, int guete, int sekunden) => _setze(tag, 0, guete, sekunden);
  void merkeBild(String tag, int guete, int sekunden) => _setze(tag, 2, guete, sekunden);

  /// Der bessere Stempel bleibt, die Zeit gehört zum ersten Mal.
  void _setze(String tag, int stelle, int guete, int sekunden) {
    final l = [...?_tage[tag]];
    if (l.isEmpty) l.addAll(const [0, 0, 0, 0]);
    if (l[stelle] == 0) l[stelle + 1] = sekunden;
    l[stelle] = math.max(l[stelle], guete.clamp(1, 3));
    _tage[tag] = l;
    _merke();
  }

  /// Für das Büro: ein Stern je gelöstem Rätsel, noch einer, wenn an einem Tag beide ohne Hilfe gelangen.
  int get sterne => _tage.values.fold(0, (n, l) => n + (l[0] > 0 ? 1 : 0) + (l[2] > 0 ? 1 : 0) + (l[0] == 3 && l[2] == 3 ? 1 : 0));
}
