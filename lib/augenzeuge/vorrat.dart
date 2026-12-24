import 'dart:convert';

import 'package:flutter/services.dart';

import 'gesicht.dart';

typedef _Json = Map<String, dynamic>;

/// Alle Worte zum Spiel. Kommt aus `content/augenzeuge/vorrat.json` (geschrieben in `tool/augenzeuge/`).
class Zeugenvorrat {
  Zeugenvorrat(this._j, this.sprache);

  static Future<Zeugenvorrat> laden(String sprache, [AssetBundle? bundle]) async =>
      Zeugenvorrat(jsonDecode(await (bundle ?? rootBundle).loadString('content/augenzeuge/vorrat.json')) as _Json, sprache);

  final _Json _j;
  final String sprache;

  String _t(Object? text) => (text! as Map)[sprache == 'de' ? 'de' : 'en'] as String;
  List<String> _texte(Object? liste) => [for (final t in liste! as List) _t(t)];

  String _abschnitt(Griff g, bool weiblich) => g == Griff.bart && weiblich ? 'schmuck' : g.name;
  late final Map<String, ({String name, List<String> teile})> _teile = {
    for (final e in (_j['teile']! as _Json).entries) e.key: (name: _t((e.value as Map)['name']), teile: _texte((e.value as Map)['texte'])),
  };

  /// „Haare“, „Hut“; bei Frauen „Schmuck“ statt „Bart“.
  String griff(Griff g, {required bool weiblich}) => _teile[_abschnitt(g, weiblich)]!.name;
  String teil(Griff g, int nr, {required bool weiblich}) => _teile[_abschnitt(g, weiblich)]!.teile[nr];

  /// Alles, was an einem Gesicht auffällt, in einem Satz für den Bildschirmleser.
  String beschreibe(Gesicht g) => [
    for (final x in Griff.values)
      if (g[x] != 0 || x.index < Griff.hut.index || x == Griff.kleidung || x == Griff.farbe) '${griff(x, weiblich: g.weiblich)}: ${teil(x, g[x], weiblich: g.weiblich)}',
  ].join(', ');

  /// Worin sich zwei Leute unterscheiden: „Hut, Farbe“.
  String unterschied(Gesicht a, Gesicht b) => [for (final x in Griff.values) if (!a.trifft(x, b)) griff(x, weiblich: b.weiblich)].join(', ');

  /// Wie die Person beschreiben muss, die das Gesicht gesehen hat.
  late final List<String> vorgaben = _texte(_j['vorgaben']);

  /// Weshalb die Person gesucht wird.
  late final List<String> gesucht = _texte(_j['gesucht']);

  /// Was zu so vielen Treffern zu sagen ist.
  List<String> urteil(int treffer) => _texte((_j['urteil']! as Map)[switch (treffer) { 8 => 'genau', >= 6 => 'nah', >= 4 => 'fern', _ => 'daneben' }]);
}
