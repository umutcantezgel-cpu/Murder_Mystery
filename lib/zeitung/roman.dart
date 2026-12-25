import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

/// Wer der Autorin schreibt. [kennung] ist der Buchstabe, unter dem ein gedruckter Brief im Spielstand steht.
typedef Leser = ({String kennung, String name, String wer, LookDef look});

/// Was jemand am Roman mitgeschrieben hat: von wem die gedruckten Briefe sind, der Reihe nach, welches Wort in welcher Lücke
/// steht (null bis zwei) und welche Schlüsse schon gefunden sind.
typedef Romanlauf = ({String briefe, Map<String, int> worte, List<String> schluesse});

/// Ein Fortsetzungsroman aus `content/zeitung/roman.json` (geschrieben in `tool/zeitung/roman.txt`) oder `roman2.json`. Nach jedem Teil wird einer von
/// drei Leserbriefen gedruckt, und der nächste Teil richtet sich danach. Teile zählen von null an.
class Roman {
  Roman(this._j, this._s, {this.nr = 0}) : leser = [
    for (final MapEntry(:key, :value) in (_j['leser'] as Map).entries)
      (kennung: '$key', name: (value[_s] as List)[0] as String, wer: (value[_s] as List)[1] as String, look: LookDef.fromJson((value['look'] as Map).cast())),
  ];

  /// So viele Romane sind geschrieben. Jeder hat seine Datei, sein Band mit Stimmen und seinen Platz im Spielstand, und alle
  /// drei heißen gleich: `roman`, `roman2` und so weiter.
  static const zahl = 2;
  static String name(int nr) => nr == 0 ? 'roman' : 'roman${nr + 1}';

  static Future<Roman> laden(String sprache, {int nr = 0, AssetBundle? bundle}) async =>
      Roman((jsonDecode(await (bundle ?? rootBundle).loadString('content/zeitung/${name(nr)}.json')) as Map).cast(), sprache, nr: nr);

  static Future<List<Roman>> alle(String sprache) => Future.wait([for (var nr = 0; nr < zahl; nr++) laden(sprache, nr: nr)]);

  final int nr;

  final Map<String, dynamic> _j;
  final String _s;

  final List<Leser> leser;

  String _text(Object? zwei) => (zwei as Map)[_s] as String;
  List<Map<String, dynamic>> get _teile => (_j['teile'] as List).cast();

  String get titel => _text(_j['titel']);
  String get von => _text(_j['von']);
  int get teile => _teile.length;

  /// So weit ist geschrieben: der Teil, auf den noch kein Brief gefolgt ist.
  int neuester(Romanlauf lauf) => lauf.briefe.length.clamp(0, teile - 1);

  String teiltitel(int teil) => _text(_teile[teil]['titel']);

  /// Vor dem ersten Teil erklärt die Redaktion, wie es geht. Danach sagt die Autorin, was sie von dem gedruckten Brief hält.
  String notiz(int teil, Romanlauf lauf) => _text(teil == 0 ? _j['vorwort'] : (_teile[teil]['notiz'] as Map)[lauf.briefe[teil - 1]]);

  /// Die Absätze eines Teils. Wo ein Wort fehlt, steht noch `[name]` (siehe [luecke]).
  List<String> absaetze(int teil, Romanlauf lauf) => [
    for (final a in (_teile[teil]['absaetze'] as List).cast<Map<String, dynamic>>())
      if (switch (a) {
        {'brief': final String b} => lauf.briefe[teil - 1] == b,
        {'wort': final String w, 'ist': final int n} => (lauf.worte[w] ?? 0) == n,
        {'schluss': final String s} => schluss(lauf) == s,
        _ => true,
      })
        _setzeEin(a[_s] as String, lauf),
  ];

  /// Die Lücke in diesem Teil: ihr Name und die drei Wörter, die hineinpassen.
  ({String name, List<String> worte})? luecke(int teil) {
    for (final a in (_teile[teil]['absaetze'] as List).cast<Map<String, dynamic>>()) {
      if (_loch.firstMatch(a[_s] as String)?[1] case final name?) return (name: name, worte: [for (final w in _formen(name)) w.first]);
    }
    return null;
  }

  static final _loch = RegExp(r'\[(\w+)\]'), _stelle = RegExp(r'\{(\w+)(?:\.(\d))?\}'), _satzanfang = RegExp(r'(^|[.!?:]\s+)[„“]?$');

  List<List<String>> _formen(String wort) => [for (final f in ((_j['worte'] as Map)[wort] as Map)[_s] as List) (f as List).cast()];

  String _setzeEin(String text, Romanlauf lauf) => text.replaceAllMapped(_stelle, (m) {
    final formen = _formen(m[1]!)[lauf.worte[m[1]] ?? 0], wort = formen[int.parse(m[2] ?? '1') - 1];
    return _satzanfang.hasMatch(text.substring(0, m.start)) ? wort[0].toUpperCase() + wort.substring(1) : wort;
  });

  /// Teilt einen Absatz an seiner Lücke; ohne Lücke ist der zweite Teil `null`.
  static (String, String?) umLuecke(String absatz) => switch (_loch.firstMatch(absatz)) {
    final m? => (absatz.substring(0, m.start), absatz.substring(m.end)),
    null => (absatz, null),
  };

  bool hatBriefe(int teil) => teil < teile - 1;

  String brief(int teil, String leser) => _text((_teile[teil]['brief'] as Map)[leser]);

  /// Ab dem zweiten Brief: Wer zuletzt gedruckt wurde, bedankt sich. Die anderen haben es gemerkt.
  String? nachsatz(int teil, String leser, Romanlauf lauf) {
    if (teil == 0) return null;
    final gedruckt = lauf.briefe[teil - 1] == leser, liste = (_j[gedruckt ? 'dank' : 'vergessen'] as Map)[leser] as List;
    // Der wievielte Dank oder die wievielte Beschwerde es ist, entscheidet, welcher Satz dran ist.
    final schon = [for (var i = 0; i < teil - 1; i++) lauf.briefe[i] == leser].where((g) => g == gedruckt).length;
    return schon < liste.length ? _text(liste[schon]) : null;
  }

  Iterable<String> get schluesse => (_j['schluss'] as Map).keys.cast();
  String schlussname(String schluss) => _text((_j['schluss'] as Map)[schluss]);

  /// Wessen Briefe am häufigsten gedruckt wurden, bekommt seinen Schluss. Liegen alle drei gleichauf, gehört er allen; liegen zwei
  /// vorn, gewinnt, wer zuletzt gedruckt wurde.
  String? schluss(Romanlauf lauf) {
    if (lauf.briefe.length < teile - 1) return null;
    final zahl = {for (final l in leser) l.kennung: l.kennung.allMatches(lauf.briefe).length};
    final hoch = zahl.values.reduce((a, b) => a > b ? a : b), tief = zahl.values.reduce((a, b) => a < b ? a : b);
    if (hoch - tief <= 1) return 'alle';
    return lauf.briefe.split('').lastWhere((b) => zahl[b] == hoch);
  }
}
