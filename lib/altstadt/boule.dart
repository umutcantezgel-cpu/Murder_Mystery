import 'dart:convert';

import 'package:flutter/services.dart';

import '../boule/partie.dart';
import '../boule/regeln.dart';
import '../l10n/sprache.dart';

/// Wer im Stadtpark Boule spielt und was dabei gesagt wird (`content/altstadt/boule.json`, Quelle `tool/altstadt/boule.py`).
class Bouleheft {
  Bouleheft(this._j) : gegner = {for (final g in (_j['gegner']! as List).cast<Map<String, Object?>>()) g['id']! as String: Boulegegner(g)};
  final Map<String, Object?> _j;
  final Map<String, Boulegegner> gegner;

  String get kiste => _j['kiste']! as String;
  String get platz => _j['platz']! as String;

  /// Wo die Kiste mit den Kugeln steht: am Anfang des Bouleplatzes, neben der Kastanie.
  static const kistenort = (41.45, 31.5);

  static const spieler = {'mila', 'albert', 'gustl', 'rosa', 'emil'};

  static final Map<String, Future<Bouleheft>> _geladen = {};

  /// Für Tests: beim nächsten Mal neu lesen.
  static void vergiss() => _geladen.clear();

  static Future<Bouleheft> laden() {
    final pfad = sprache.value == 'de' ? 'content/altstadt/boule.json' : 'content/altstadt/${sprache.value}/boule.json';
    return _geladen[pfad] ??= rootBundle.loadString(pfad).then((t) => Bouleheft((jsonDecode(t) as Map).cast()));
  }
}

class Boulegegner {
  Boulegegner(this._j);
  final Map<String, Object?> _j;

  String get id => _j['id']! as String;
  String get art => _j['art']! as String;
  int get stufe => _j['stufe']! as int;
  late final List<List<String>> geschichten = [for (final g in _j['geschichten']! as List) (g as List).cast()];

  /// Der [n]-te Satz zu [was]; reihum, damit sich nichts gleich wiederholt.
  String satz(String was, int n) {
    final l = _j[was]! as List;
    return l[n % l.length] as String;
  }

  Hand get hand => haende[stufe - 1];

  /// Von Mila, deren Kugeln zum Teich wollen, bis zu Emil, der seit dreißig Jahren Briefkästen trifft.
  static const haende = [
    Hand(streuung: 0.72, mut: 0, blick: 0),
    Hand(streuung: 0.46, mut: 0.2, blick: 0.4),
    Hand(streuung: 0.32, mut: 0.35),
    Hand(streuung: 0.22, mut: 0.9),
    Hand(streuung: 0.14, mut: 0.7),
  ];
}

/// Was vom Boule gemerkt wird: die Bilanz mit jedem und die angefangene Partie.
class Boulestand {
  Boulestand();

  factory Boulestand.ausJson(Map<String, Object?> j) {
    final s = Boulestand()..kann = j['kann'] as bool? ?? false;
    for (final e in (j['bilanz'] as Map? ?? const {}).entries) {
      s.bilanz[e.key as String] = (e.value as List).cast<int>().toList();
    }
    if (j['partie'] case final Map p) {
      s.partie = (gegner: p['gegner'] as String, ich: p['ich'] as int, er: p['er'] as int, anwurf: Seite.values.byName(p['anwurf'] as String), runde: p['runde'] as int);
    }
    return s;
  }

  /// Gewonnen, verloren.
  final Map<String, List<int>> bilanz = {};

  /// Wie es steht, wenn man mitten in einer Partie gegangen ist. Gemerkt wird nach jeder Runde.
  ({String gegner, int ich, int er, Seite anwurf, int runde})? partie;

  /// Hat schon geworfen und braucht keine Erklärung mehr.
  bool kann = false;

  List<int> mit(String wer) => bilanz[wer] ??= [0, 0];
  int gespielt(String wer) => (bilanz[wer] ?? const [0]).fold(0, (a, b) => a + b);

  Map<String, Object?> toJson() => {
    'bilanz': bilanz,
    'kann': kann,
    'partie': ?switch (partie) { null => null, final p => {'gegner': p.gegner, 'ich': p.ich, 'er': p.er, 'anwurf': p.anwurf.name, 'runde': p.runde} },
  };
}
