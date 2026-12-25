import 'dart:math' as math;

/// Wie weit jemand mit dem Schlüsselbrett ist. Liegt als eine Angabe im Spielstand (`MetaStore.hotel`).
class Hotelstand {
  Hotelstand(this._j, [this._sichern]);

  final Map<String, Object?> _j;
  final void Function(Map<String, Object?>)? _sichern;

  static const stockwerke = 4, jeStock = 12, zimmer = stockwerke * jeStock;

  /// Der Schlüssel, zu dem es kein Zimmer gibt.
  static const letzter = zimmer + 1;

  /// So viele Zimmer eines Stockwerks müssen erzählt sein, bis Herr Leise Tee aufsetzt.
  static const fuerTee = 9;

  late final Map<int, int> _sterne = {
    if (_j['sterne'] case final Map m)
      for (final e in m.entries)
        if ((int.tryParse('${e.key}'), e.value) case (final nr?, final num n) when nr >= 1 && nr <= letzter) nr: n.toInt().clamp(1, 3),
  };

  static Set<int> _zahlen(Object? v) => {if (v is List) ...v.whereType<int>()};

  /// Was in der Runde schon jemand erzählt hat: Wer dabei war, kennt die Auflösung.
  late final Set<int> _erzaehlt = _zahlen(_j['erzaehlt']);
  late final Set<int> tees = _zahlen(_j['tees']);

  int sterne(int nr) => _sterne[nr] ?? 0;
  bool erzaehlt(int nr) => _erzaehlt.contains(nr);
  bool bekannt(int nr) => sterne(nr) > 0 || erzaehlt(nr);

  int get alleSterne => _sterne.values.fold(0, (a, b) => a + b);
  int get geloest => _sterne.length;
  int get bekannte => {..._sterne.keys, ..._erzaehlt}.length;

  static Iterable<int> imStock(int stock) => [for (var i = 1; i <= jeStock; i++) stock * jeStock + i];
  int bekannteIn(int stock) => imStock(stock).where(bekannt).length;
  bool teeFertig(int stock) => bekannteIn(stock) >= fuerTee;

  /// Der erste Tee, der wartet.
  int? get wartenderTee => [for (var i = 0; i < stockwerke; i++) i].where((i) => teeFertig(i) && !tees.contains(i)).firstOrNull;

  /// Wer alles von ihm weiß, darf nach dem letzten Schlüssel fragen.
  bool get letzterOffen => tees.length >= stockwerke || bekannt(letzter);
  bool offen(int nr) => nr != letzter || letzterOffen;

  /// Das nächste Zimmer, das man noch nicht kennt, nach [nach] zuerst.
  int? naechstes([int nach = 0]) {
    final offene = [for (var i = 1; i <= letzter; i++) if (!bekannt(i) && offen(i)) i];
    return offene.where((i) => i > nach).firstOrNull ?? offene.firstOrNull;
  }

  /// Das angefangene Gespräch, falls es zu diesem Zimmer gehört.
  Map<String, Object?>? gespraech(int nr) => switch (_j['gespraech']) { final Map m when m['nr'] == nr => m.cast(), _ => null };
  int? get angefangen => switch (_j['gespraech']) { final Map m => m['nr'] as int?, _ => null };

  void merkeGespraech(Map<String, Object?>? was) => _sichern?.call({..._j, 'gespraech': was}..removeWhere((_, v) => v == null));

  void merke(int nr, int sterne) => _sichern?.call({
    ..._j,
    'sterne': {for (final e in _sterne.entries) '${e.key}': e.value, '$nr': math.max(this.sterne(nr), sterne)},
  }..remove('gespraech'));

  void merkeErzaehlt(int nr) => _sichern?.call({..._j, 'erzaehlt': [...{..._erzaehlt, nr}]});
  void merkeTee(int stock) => _sichern?.call({..._j, 'tees': [...{...tees, stock}]});
}
