import 'dart:math' as math;

import '../generalprobe/probe.dart';
import 'nummer.dart';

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

  // --- Generalprobe ------------------------------------------------------------------

  Map<String, Object?> get _probe => switch (_j['probe']) { final Map m => m.cast(), _ => const {} };
  Map<String, Object?> _karte(String was) => switch (_probe[was]) { final Map m => m.cast(), _ => const {} };

  /// Ganze Proben, und wie viele Mäuse dabei insgesamt geklatscht haben.
  int get proben => (_probe['zahl'] as num?)?.toInt() ?? 0;
  int get maeuse => (_probe['maeuse'] as num?)?.toInt() ?? 0;

  /// Der höchste Beifall je Nummer, von null bis hundert.
  int? bester(Nummernart art) => (_karte('beste')[art.name] as num?)?.toInt();

  /// Das Programm eines Tages gilt beim ersten Mal. Hier steht, was dabei herauskam.
  List<int>? probentag(String tag) => switch (_karte('tage')[tag]) { final List l => [for (final x in l) (x as num).toInt()], _ => null };
  int get probentage => _karte('tage').length;

  void merkeProbe(Probe p) {
    final beste = {..._karte('beste')}, tag = p.plan.tag, tage = {..._karte('tage')}, neu = tag == null || !tage.containsKey(tag);
    for (final MapEntry(key: art, value: b) in p.beifall.entries) {
      beste[art.name] = math.max<int>(b, bester(art) ?? 0);
    }
    if (tag != null && neu) tage[tag] = [...p.beifall.values];
    final alle = tage.keys.toList()..sort();
    _sichern?.call({
      ..._j,
      'probe': {
        ..._probe,
        'beste': beste,
        if (!p.plan.uebung && neu) ...{'zahl': proben + 1, 'maeuse': maeuse + p.maeuse},
        // Ein halbes Jahr zum Zurückblättern reicht.
        'tage': {for (final k in alle.skip(math.max(0, alle.length - 180))) k: tage[k]},
      },
    });
  }

  /// Für das Büro: jeder Probentag einen, dazu die Mäuse, die immer wiederkommen.
  int get sterne => probentage + maeuse ~/ 100;
}
