/// Was von den bunten Abenden bleibt. Liegt als eine Angabe im Spielstand (`MetaStore.bunterabend`).
class Bunterabendstand {
  Bunterabendstand(this._j, [this._sichern]);

  final Map<String, Object?> _j;
  final void Function(Map<String, Object?>)? _sichern;

  /// Abende bis zum Schlussapplaus, und wie viele davon gewonnen.
  int get abende => (_j['abende'] as num?)?.toInt() ?? 0;
  int get siege => (_j['siege'] as num?)?.toInt() ?? 0;

  /// Welche Fragen bei „Wer von uns?“ schon dran waren.
  List<int> get gehabt => [if (_j['gehabt'] case final List l) ...l.whereType<int>()];

  void merkeGehabt(Iterable<int> was) => _sichern?.call({..._j, 'gehabt': [...was]});
  void merkeEnde({required bool gewonnen}) => _sichern?.call({..._j, 'abende': abende + 1, 'siege': siege + (gewonnen ? 1 : 0)});
}
