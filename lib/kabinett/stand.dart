import 'dart:math' as math;

/// Was jemand im Rätselkabinett geschafft hat. Liegt als eine Angabe im Spielstand (`MetaStore.kabinett`).
class Kabinettstand {
  Kabinettstand(this._j, [this._sichern]);

  final Map<String, Object?> _j;
  final void Function(Map<String, Object?>)? _sichern;

  static Map<String, List<int>> _listen(Object? v) => {
    if (v is Map)
      for (final e in v.entries)
        if (e.value is List) '${e.key}': [for (final x in e.value as List) if (x is num) x.toInt()],
  };

  /// Rätsel der langen Geschichte: `ravensmoor_03.r_uhr` und der beste Stempel. Drei heißt ohne Hilfe.
  late final Map<String, int> stempel = {
    if (_j['stempel'] case final Map m)
      for (final e in m.entries)
        if (e.value is num) '${e.key}': (e.value as num).toInt().clamp(1, 3),
  };

  /// Frische Aufgaben je Art: wie viele gelöst, wie viele davon ohne Hilfe, die höchste gelöste Stufe.
  late final Map<String, List<int>> _frisch = _listen(_j['frisch']);

  /// Runden des Tages: fünf Stempel (null, solange offen) und die Sekunden dafür.
  late final Map<String, List<int>> _tage = _listen(_j['tage']);

  void _merke() => _sichern?.call({'stempel': stempel, 'frisch': _frisch, 'tage': _tage});

  /// Ein Rätsel der Geschichte ist gelöst. Der bessere Stempel bleibt.
  void merkeStempel(String kennung, int guete) {
    if ((stempel[kennung] ?? 0) >= guete) return;
    stempel[kennung] = guete.clamp(1, 3);
    _merke();
  }

  List<int> _von(String art) => switch (_frisch[art]) { final l? when l.length == 3 => l, _ => const [0, 0, 0] };
  int frisch(String art) => _von(art)[0];
  int frischOhneHilfe(String art) => _von(art)[1];

  /// Bis hierhin darf man wählen: eine Stufe über der höchsten gelösten.
  int offeneStufe(String art) => math.min(_von(art)[2] + 1, 5);

  void merkeFrisch(String art, int stufe, int guete) {
    final l = _von(art);
    _frisch[art] = [l[0] + 1, l[1] + (guete == 3 ? 1 : 0), math.max(l[2], stufe)];
    _merke();
  }

  static const jeTag = 5;

  /// Die fünf Stempel eines Tages.
  List<int> tag(String tag) => switch (_tage[tag]) { final l? when l.length > jeTag => l.sublist(0, jeTag), _ => List.filled(jeTag, 0) };
  int sekunden(String tag) => switch (_tage[tag]) { final l? when l.length > jeTag => l[jeTag], _ => 0 };
  bool tagFertig(String t) => !tag(t).contains(0);
  int get tageFertig => _tage.keys.where(tagFertig).length;

  void merkeTag(String t, int stelle, int guete, int sek) {
    final l = [...tag(t), sekunden(t) + (tag(t)[stelle] == 0 ? sek : 0)];
    l[stelle] = math.max(l[stelle], guete);
    _tage[t] = l;
    _merke();
  }

  /// Wie viel Übung jemand in einer Art hat. [gestempelt] sind die Rätsel der Geschichte.
  static const _raenge = [3, 12, 30];
  int rang(String art, int gestempelt) => _raenge.where((n) => frisch(art) + gestempelt >= n).length;

  /// Für das Büro: Je drei saubere Stempel, je drei frische Aufgaben ohne Hilfe und jede volle Runde
  /// bringen einen Stern, eine Runde ganz ohne Hilfe zwei.
  int get sterne =>
      stempel.values.where((g) => g == 3).length ~/ 3 +
      _frisch.keys.fold(0, (n, a) => n + frischOhneHilfe(a)) ~/ 3 +
      _tage.keys.where(tagFertig).fold(0, (n, t) => n + (tag(t).every((g) => g == 3) ? 2 : 1));
}
