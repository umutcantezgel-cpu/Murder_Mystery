import 'dart:math' as math;

import 'roman.dart' show Roman, Romanlauf;

/// Wie weit jemand mit dem Krimi einer Woche ist: der Tipp (`-1` für keinen), an welchem Tag er fiel, wer durchgestrichen ist
/// und ob die Auflösung gelesen ist.
typedef Krimistand = ({int tipp, int tag, Set<int> gestrichen, bool gelesen, bool richtig});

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

  /// Je Fall: Tipp, Tag des Tipps, Durchgestrichene als Bitmuster, 0 offen, 1 daneben, 2 richtig. Im Sammelband dazu, bis
  /// zu welchem Tag gelesen ist.
  late final Map<String, List<int>> _krimis = {
    if (_j['krimi'] case final Map m)
      for (final e in m.entries)
        if (e.value case final List l when (l.length == 4 || l.length == 5) && l.every((x) => x is num)) '${e.key}': [for (final x in l) (x as num).toInt()],
  };

  Krimistand krimi(String woche) {
    final l = _krimis[woche] ?? const [-1, 0, 0, 0];
    return (tipp: l[0], tag: l[1], gestrichen: {for (var i = 0; i < 5; i++) if (l[2] >> i & 1 == 1) i}, gelesen: l[3] > 0, richtig: l[3] == 2);
  }

  List<int> _krimi(String woche) => _krimis.putIfAbsent(woche, () => [-1, 0, 0, 0]);

  /// Unter welchem Namen ein Fall aus dem Sammelband steht: Wer ihn schon in seiner Woche gelöst hat, hat ihn gelöst.
  String krimiKennung({required String fall, required String woche}) => krimi(woche).gelesen ? woche : fall;

  /// Bis zu welchem Tag ein Fall im Sammelband gelesen ist, von 1 an; 0 heißt: noch nicht aufgeschlagen.
  int aufgeschlagen(String fall) => switch (_krimis[fall]) { final l? when l.length == 5 => l[4], _ => 0 };

  void schlageAuf(String fall, int tag) {
    final l = _krimi(fall);
    if (l.length == 4) l.add(0);
    if (l[4] >= tag) return;
    l[4] = tag;
    _merke();
  }

  void streicheVerdacht(String woche, int person) {
    final l = _krimi(woche);
    if (l[3] > 0) return;
    l[2] ^= 1 << person;
    if (l[2] >> person & 1 == 1 && l[0] == person) l[0] = -1;
    _merke();
  }

  /// Der Tipp zählt ab dem Tag, an dem er zuletzt geändert wurde. Noch einmal derselbe nimmt ihn zurück.
  void tippe(String woche, int person, int tag) {
    final l = _krimi(woche);
    if (l[3] > 0) return;
    l[0] = l[0] == person ? -1 : person;
    l[1] = tag;
    l[2] &= ~(1 << person);
    _merke();
  }

  void loeseKrimi(String woche, {required bool richtig}) {
    final l = _krimi(woche);
    if (l[3] > 0) return;
    l[3] = richtig ? 2 : 1;
    _merke();
  }

  /// Wer früh richtig liegt, bekommt mehr: bis Mittwoch drei Sterne, bis Freitag zwei, danach einen.
  static int krimisterne(int tag) => tag <= 3 ? 3 : (tag <= 5 ? 2 : 1);

  int get krimisRichtig => _krimis.values.where((l) => l[3] == 2).length;

  /// Wie weit die Fortsetzungsromane geschrieben sind.
  late final List<Romanlauf> _romane = [for (var nr = 0; nr < Roman.zahl; nr++) _liesLauf(_j[Roman.name(nr)])];

  static Romanlauf _liesLauf(Object? j) => switch (j) {
    {'briefe': final String b, 'worte': final Map w, 'schluesse': final List s} => (briefe: b, worte: {for (final e in w.entries) if (e.value case final num n) '${e.key}': n.toInt()}, schluesse: [...s.whereType<String>()]),
    _ => (briefe: '', worte: const {}, schluesse: const []),
  };
  Romanlauf roman(int nr) => _romane[nr];

  void _schreibe(int nr, {String? briefe, Map<String, int>? worte, List<String>? schluesse}) {
    final r = _romane[nr];
    _romane[nr] = (briefe: briefe ?? r.briefe, worte: worte ?? r.worte, schluesse: schluesse ?? r.schluesse);
    _merke();
  }

  void setzeWort(int nr, String luecke, int wort) => _schreibe(nr, worte: {...roman(nr).worte, luecke: wort});

  void druckeBrief(int nr, String leser) => _schreibe(nr, briefe: roman(nr).briefe + leser);

  void merkeSchluss(int nr, String schluss) {
    if (!roman(nr).schluesse.contains(schluss)) _schreibe(nr, schluesse: [...roman(nr).schluesse, schluss]);
  }

  void beginneRomanNeu(int nr) => _schreibe(nr, briefe: '', worte: const {});

  /// Der erste Schluss bringt drei Sterne, jeder weitere noch zwei.
  static int romansterne(int schluesse) => schluesse == 0 ? 0 : 1 + 2 * schluesse;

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
    if (_krimis.isNotEmpty) 'krimi': _krimis,
    for (final (nr, r) in _romane.indexed)
      if (r.briefe.isNotEmpty || r.worte.isNotEmpty || r.schluesse.isNotEmpty) Roman.name(nr): {'briefe': r.briefe, 'worte': r.worte, 'schluesse': r.schluesse},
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

  /// Für das Büro: ein Stern je gelöstem Rätsel, noch einer, wenn an einem Tag beide ohne Hilfe gelangen, dazu die aus den
  /// Wochenkrimis und den Romanen.
  int get sterne =>
      _tage.values.fold(0, (n, l) => n + (l[0] > 0 ? 1 : 0) + (l[2] > 0 ? 1 : 0) + (l[0] == 3 && l[2] == 3 ? 1 : 0)) +
      _krimis.values.where((l) => l[3] == 2).fold<int>(0, (n, l) => n + krimisterne(l[1])) +
      _romane.fold<int>(0, (n, r) => n + romansterne(r.schluesse.length));
}
