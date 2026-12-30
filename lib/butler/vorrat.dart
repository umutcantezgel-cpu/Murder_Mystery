import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle, rootBundle;

import 'pinsel.dart';

typedef _J = Map<String, Object?>;

/// Was zu einer Aufgabe zu sagen ist. [zeugnis] ist die feine Art, [klar] die Wahrheit.
typedef Auftrag = ({String id, Zimmer? zimmer, String befehl, String wie, String zeugnis, String klar});

/// Ein Satz aus dem Arbeitszeugnis und was er bedeutet.
typedef Zeugnissatz = ({String satz, String klar});

/// Einer der zwölf Abende. [wirt] ist ein Gesicht aus `gaeste` oder eines der drei, um die es geht.
typedef Abend = ({int nr, Gast wirt, String wer, int schwer, double tempo, String haupt, List<String> aufgaben, String titel, String ding, String vor, String gut, String schlecht});

/// Alle Texte von „Der Butler war’s!“ in einer Sprache, geschrieben in `tool/butler/`.
class Butlervorrat {
  Butlervorrat(this._j, this.sprache);

  static Future<Butlervorrat> laden(String sprache, [AssetBundle? bundle]) async => Butlervorrat(jsonDecode(await (bundle ?? rootBundle).loadString('content/butler/vorrat.json')) as _J, sprache);

  final _J _j;
  final String sprache;

  String _t(Object? paar) => (paar! as List)[sprache == 'de' ? 0 : 1] as String;
  List<String> _liste(Object? l) => [for (final p in l! as List) _t(p)];

  late final Map<String, Auftrag> auftraege = {
    for (final MapEntry(key: id, value: v) in (_j['aufgaben']! as _J).entries)
      if (v case final _J a) id: (id: id, zimmer: Zimmer.values.asNameMap()[a['zimmer']], befehl: _t(a['befehl']), wie: _t(a['wie']), zeugnis: _t(a['zeugnis']), klar: _t(a['klar'])),
  };

  late final Map<String, List<String>> _worte = {for (final e in (_j['worte']! as _J).entries) e.key: _liste(e.value)};
  List<String> worte(String art) => _worte[art]!;

  late final Map<Zimmer, String> zimmer = {for (final z in Zimmer.values) z: _t((_j['zimmer']! as _J)[z.name])};
  String zimmername(int i) => zimmer[Zimmer.values[i]]!;
  late final String hauptgang = _t((_j['zimmer']! as _J)['haupt']);
  late final List<String> leute = _liste(_j['leute']);
  late final String contenance = _t(_j['contenance']), zeigefinger = _t(_j['zeigefinger']), anselm = _t(_j['anselm']);

  late final List<Abend> abende = [
    for (final (i, a) in (_j['abende']! as List).cast<_J>().indexed)
      (
        nr: i,
        wirt: switch (a['wirt']) { final int n => gaeste[n], 'zeigefinger' => inspektor, _ => madame },
        wer: switch (a['wirt']) { final int n => leute[n], 'zeigefinger' => zeigefinger, _ => contenance },
        schwer: a['schwer']! as int,
        tempo: (a['tempo']! as num).toDouble(),
        haupt: a['haupt']! as String,
        aufgaben: (a['aufgaben']! as List).cast<String>(),
        titel: _t(a['titel']),
        ding: _t(a['ding']),
        vor: _t(a['vor']),
        gut: _t(a['gut']),
        schlecht: _t(a['schlecht']),
      ),
  ];

  late final ({String titel, List<String> text}) schluss = switch (_j['schluss']! as _J) { final s => (titel: _t(s['titel']), text: _liste(s['text'])) };

  List<Zeugnissatz> _saetze(Object? l) => [for (final s in (l! as List).cast<_J>()) (satz: _t(s['satz']), klar: _t(s['klar']))];
  late final List<List<Zeugnissatz>> zeugnis = [for (final n in _j['zeugnis']! as List) _saetze(n)];
  late final List<Zeugnissatz> fleck = _saetze(_j['fleck']);
}
