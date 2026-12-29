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

  Map<String, Object?> get _folgen => {if (_j['folgen'] case final Map m) for (final e in m.entries) '${e.key}': e.value};

  /// Abende der Staffel „Hinter dem Vorhang“, von null an gezählt: gespielt, und dabei richtig gelegen.
  bool gespielt(int folge) => _folgen.containsKey('$folge');
  bool richtig(int folge) => _folgen['$folge'] == true;
  bool get warHinten => _folgen.isNotEmpty;

  /// Der erste Abend, den man noch nicht kennt, nach dem letzten wieder der letzte.
  int naechsteFolge(int alle) => [for (var i = 0; i < alle; i++) if (!gespielt(i)) i].firstOrNull ?? alle - 1;

  void merkeFolge(int folge, {required bool richtig}) => _sichern?.call({..._j, 'folgen': {..._folgen, '$folge': richtig || this.richtig(folge)}});
  void merkeGehabt(Iterable<int> was) => _sichern?.call({..._j, 'gehabt': [...was]});
  void merkeEnde({required bool gewonnen}) => _sichern?.call({..._j, 'abende': abende + 1, 'siege': siege + (gewonnen ? 1 : 0)});
}
