import 'dart:convert';

import 'package:flutter/services.dart';

import 'stand.dart';

/// Alles, was in der Stammrunde gesagt und geschrieben wird. Kommt aus `content/stammrunde/vorrat.json` (geschrieben in
/// `tool/stammrunde/`).
class Stammrundenvorrat {
  Stammrundenvorrat(this._j, this.sprache);

  static Future<Stammrundenvorrat> laden(String sprache, [AssetBundle? bundle]) async =>
      Stammrundenvorrat(jsonDecode(await (bundle ?? rootBundle).loadString('content/stammrunde/vorrat.json')) as Map<String, dynamic>, sprache);

  final Map<String, dynamic> _j;
  final String sprache;
  bool get _de => sprache == 'de';

  String _t(Object? paar) => (paar! as List)[_de ? 0 : 1] as String;
  List<String> _texte(Object? liste) => [for (final p in liste! as List) _t(p)];
  Map<String, T> _tafel<T>(String was, T Function(Map<String, dynamic>) eines) => {for (final e in (_j[was]! as List).cast<Map<String, dynamic>>()) e['id'] as String: eines(e)};

  late final Map<String, List<String>> protokoll = {for (final MapEntry(:key, :value) in (_j['protokoll']! as Map<String, dynamic>).entries) key: _texte(value)};
  late final Map<String, List<String>> zwirn = {for (final MapEntry(:key, :value) in (_j['zwirn']! as Map<String, dynamic>).entries) key: _texte(value)};

  /// Was an den Pokal kommt, der Reihe nach.
  late final List<String> dinge = [for (final e in _tafel('dinge', (e) => _t(e['name'])).values) e];
  late final Map<String, ({String titel, String wofuer})> _schilder = _tafel('schilder', (e) => (titel: _t(e['titel']), wofuer: _t(e['wofuer'])));
  late final Map<String, ({String titel, String wie, String ding})> _vorhaben = _tafel('vorhaben', (e) => (titel: _t(e['titel']), wie: _t(e['wie']), ding: _t(e['ding'])));
  ({String titel, String wofuer}) schild(Tuerschild s) => _schilder[s.name]!;
  ({String titel, String wie, String ding}) vorhaben(Vorhaben v) => _vorhaben[v.name]!;

  late final List<String> rede = _texte(_j['rede']);
  late final List<String> namen = _texte(_j['namen']);

  /// Nach wie vielen Spielen der Schriftführer etwas an den Rand schreibt. `null` steht für den letzten Stuhl.
  late final List<({int? ab, String text})> notizen = [for (final e in (_j['notizen']! as List).cast<Map<String, dynamic>>()) (ab: e['ab'] as int?, text: _t(e['text']))];

  /// Der Satz unter dem Pokal.
  String get boden => _de ? 'Wer zuletzt geht, macht das Licht aus.' : 'Last one out, turn off the light.';

  /// „Mira, Jonas und Kim“.
  String reihe(List<String> namen) => switch (namen.length) {
    0 => '',
    1 => namen.first,
    _ => '${namen.sublist(0, namen.length - 1).join(', ')} ${_de ? 'und' : 'and'} ${namen.last}',
  };

  static const _mal = ['', 'ersten', 'zweiten', 'dritten', 'vierten', 'fünften', 'sechsten', 'siebten', 'achten', 'neunten', 'zehnten', 'elften', 'zwölften'];
  static const _viele = ['', 'one', 'two', 'three', 'four', 'five', 'six', 'seven', 'eight', 'nine', 'ten', 'eleven', 'twelve'];

  /// „Zum dritten Mal“, „three in a row“.
  String zahl(int n) => _de ? (n < _mal.length ? _mal[n] : 'wiederholten') : (n < _viele.length ? _viele[n] : 'far too many');
}

/// Was zu einem Spiel im Buch steht.
class Protokolleintrag {
  const Protokolleintrag({required this.runde, required this.spiel, required this.saetze, required this.notiz});
  final int runde;
  final Spielrunde spiel;
  final List<String> saetze;

  /// Die Randnotiz des Schriftführers, wenn er hier eine geschrieben hat.
  final String? notiz;
}

/// Eine Seite im Buch: alles, was an einem Abend geschah.
class Protokollseite {
  const Protokollseite({required this.tag, required this.auftakt, required this.eintraege, required this.schluss});
  final String tag, auftakt, schluss;
  final List<Protokolleintrag> eintraege;
}

/// Setzt das Protokoll aus den Sätzen im Vorrat zusammen. Dieselben Spiele ergeben immer denselben Text, und kein Satz
/// kommt zweimal, bevor nicht alle dran waren.
class Protokollbuch {
  Protokollbuch(this.vorrat, this.lauf, this.name, this.titel) {
    var tag = '';
    for (var i = 0; i < lauf.runden.length; i++) {
      final r = lauf.runden[i], neuer = r.tag != tag;
      if (neuer) {
        tag = r.tag;
        final alle = <String>{for (final s in lauf.runden) if (s.tag == tag) ...s.leute};
        seiten.add(Protokollseite(tag: tag, auftakt: _satz('auftakt', {'alle': vorrat.reihe([for (final p in alle) name(p)])}), eintraege: [], schluss: _satz('schluss')));
      }
      seiten.last.eintraege.add(Protokolleintrag(runde: i, spiel: r, saetze: _saetze(i, r), notiz: _notiz(i)));
    }
  }

  final Stammrundenvorrat vorrat;
  final Rundenlauf lauf;

  /// Wie jemand heute heißt, und wie ein Spiel heißt.
  final String Function(String id) name;
  final String Function(Spielrunde r) titel;
  final List<Protokollseite> seiten = [];
  final Map<String, int> _dran = {};

  /// Der nächste Satz aus [fach]. Welcher zuerst kommt, hängt vom ersten Spieltag ab, damit nicht jede Runde gleich anfängt.
  String _satz(String fach, [Map<String, String> worte = const {}]) {
    final alle = vorrat.protokoll[fach]!, n = _dran[fach] ?? 0;
    _dran[fach] = n + 1;
    final start = fach.startsWith('pokal') || fach == 'ding' ? 0 : fach.length * 7 + Rundenlauf.woche(lauf.runden.first.tag);
    final satz = alle[(start + n) % alle.length].replaceAllMapped(RegExp(r'\{(\w+)\}'), (m) => worte[m[1]] ?? '');
    return satz.replaceFirstMapped(RegExp(r'^\p{Ll}', unicode: true), (m) => m[0]!.toUpperCase());
  }

  List<String> _saetze(int i, Spielrunde r) {
    final g = lauf.gangVon(i), besonders = [for (final e in r.glanz.entries) if (e.value.length == 1) (e.key, e.value.single)];
    return [
      _satz('spiel.${vorrat.protokoll.containsKey('spiel.${r.spiel}') ? r.spiel : Spielrunde.fremd}', {'spiel': titel(r)}),
      if (r.sieger.isNotEmpty)
        _satz('sieg', {'wer': vorrat.reihe([for (final p in r.sieger) name(p)])})
      else if (r.geschafft case final ja?)
        _satz(ja ? 'gemeinsam.ja' : 'gemeinsam.nein')
      else
        _satz('niemand'),
      // Höchstens zwei Leute werden eigens erwähnt, jedes Mal andere Fächer zuerst.
      for (final (g, wer) in [for (var k = 0; k < besonders.length && k < 2; k++) besonders[(i + k) % besonders.length]]) _satz('glanz.${g.name}', {'n': name(wer)}),
      if (g != null) ...[
        if (g.vorher == null)
          _satz('pokal.erst', {'n': name(g.wer)})
        else if (!g.verteidigt)
          _satz('pokal.neu', {'n': name(g.wer), 'alt': name(g.vorher!)})
        else if (g.serie >= 3)
          _satz('pokal.serie', {'n': name(g.wer), 'zahl': vorrat.zahl(g.serie)})
        else
          _satz('pokal.bleibt', {'n': name(g.wer)}),
        if (!g.verteidigt && g.dinge <= vorrat.dinge.length) _satz('ding', {'ding': vorrat.dinge[g.dinge - 1]}),
      ],
      if (r.beifall case final b?) _satz('beifall.${const ['null', 'eins', 'zwei', 'drei'][b.clamp(0, 3)]}'),
    ];
  }

  /// Fällt der letzte Stuhl auf ein Spiel, zu dem ohnehin etwas am Rand steht, steht beides da.
  String? _notiz(int i) {
    final hier = [for (final n in vorrat.notizen) if (n.ab == null ? lauf.geschafft[Vorhaben.stuhl] == i : n.ab == i + 1) n.text];
    return hier.isEmpty ? null : hier.join(' ');
  }
}
