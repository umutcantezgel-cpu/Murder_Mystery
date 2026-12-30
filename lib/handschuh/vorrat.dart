import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/services.dart' show AssetBundle, rootBundle;
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import 'waffe.dart';

typedef _J = Map<String, Object?>;

/// Jemand aus dem Fechtclub Blauer Fleck.
class Clubmitglied {
  Clubmitglied._(this._j, this._t, this.platz);
  final _J _j;
  final String Function(Object?) _t;

  /// Der Reihe nach, von null an. Zuletzt kommt die Fechtmeisterin.
  final int platz;

  String get id => _j['id']! as String;
  late final look = LookDef.fromJson(_j['look']! as _J);
  late final String name = _t(_j['name']), amt = _t(_j['amt']);
  String wort(String was) => _t(_j[was]);
  List<String> worte(String was) => [for (final p in _j[was]! as List) _t(p)];
  Set<Waffe> _waffen(String was) => {for (final w in _j[was]! as List) Waffe.values.byName(w as String)};
  late final Set<Waffe> gut = _waffen('gut'), schwach = _waffen('schwach');

  /// Wie gut ein Schlag mit dieser Waffe wird, von null bis hundert. [staerke] geht von eins bis drei.
  int schlag(Waffe w, int staerke, math.Random z) => ((const [44, 60, 76][staerke.clamp(1, 3) - 1]) + (gut.contains(w) ? 14 : 0) - (schwach.contains(w) ? 24 : 0) + z.nextInt(23) - 11).clamp(4, 98);

  /// Am liebsten greift jeder zu dem, was er kann.
  Waffe greiftZu(List<Waffe> uebrig, math.Random z) {
    final lieb = [for (final w in uebrig) if (gut.contains(w)) w], egal = [for (final w in uebrig) if (!schwach.contains(w)) w];
    final aus = lieb.isNotEmpty && z.nextInt(4) > 0 ? lieb : (egal.isEmpty ? uebrig : egal);
    return aus[z.nextInt(aus.length)];
  }

  /// Wer in einer Rüstung steckt, zeigt sein Gesicht erst nach dem Duell.
  bool get ruestung => id == 'ruestung';
}

/// Alle Texte zum Fehdehandschuh in einer Sprache, geschrieben in `tool/handschuh/`.
class Handschuhvorrat {
  Handschuhvorrat(this._j, this.sprache);

  static Future<Handschuhvorrat> laden(String sprache, [AssetBundle? bundle]) async => Handschuhvorrat.ausText(await (bundle ?? rootBundle).loadString('content/handschuh/vorrat.json'), sprache);
  Handschuhvorrat.ausText(String text, String sprache) : this(jsonDecode(text) as _J, sprache);

  final _J _j;
  final String sprache;
  String _t(Object? paar) => (paar! as List)[sprache == 'de' ? 0 : 1] as String;

  /// Höfliche Beleidigungen. Die Nummer reist mit, die Sprache nicht: Jeder liest sie in seiner.
  late final List<String> spitzen = [for (final p in _j['spitzen']! as List) _t(p)];
  String spitze(int i) => spitzen[i % spitzen.length];

  List<String> worte(String was) => [for (final p in (_j['worte']! as _J)[was]! as List) _t(p)];

  /// Eine Zeile davon, für dieselbe Runde immer dieselbe.
  String eins(String was, int saat) => switch (worte(was)) { final w => w[saat % w.length] };

  String waffe(Waffe w) => worte('waffe ${w.name}')[0];
  String anleitung(Waffe w) => worte('waffe ${w.name}')[1];

  late final List<Clubmitglied> club = [for (final (i, m) in (_j['club']! as List).cast<_J>().indexed) Clubmitglied._(m, _t, i)];
  Clubmitglied mitglied(String id) => club.firstWhere((m) => m.id == id);

  /// Sie leitet jedes Duell, und sie hat die Briefe geschrieben.
  Clubmitglied get meisterin => club.last;
}
