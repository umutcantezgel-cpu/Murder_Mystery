import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../alibi/vorrat.dart';

typedef _Json = Map<String, dynamic>;

/// Wohin es in einer Nacht geht (`tool/maulwurf/orte.txt`).
class Einsatzort {
  const Einsatzort({required this.id, required this.haus, required this.zeichen, required this.name, required this.auftrag, required this.gut, required this.schlecht});
  final String id, haus, zeichen, name, auftrag, gut, schlecht;
}

/// Wann sich die Nachtzentrale meldet.
enum Anlass { auftakt, gut, schlecht, abgelehnt, zwang, fund, anklage, jagd, siegLaterne, siegMaulwurf }

/// Alles, was in „Maulwurf im Haus“ gesagt wird. Kommt aus `content/maulwurf/vorrat.json` (geschrieben in `tool/maulwurf/`).
class Maulwurfvorrat {
  Maulwurfvorrat(this._j, this.sprache);

  static Future<Maulwurfvorrat> laden(String sprache, [AssetBundle? bundle]) async => Maulwurfvorrat(jsonDecode(await (bundle ?? rootBundle).loadString('content/maulwurf/vorrat.json')) as _Json, sprache);

  final _Json _j;
  final String sprache;

  String _t(Object? text) => (text! as Map)[sprache == 'de' ? 'de' : 'en'] as String;
  List<String> _texte(Object? liste) => [for (final t in liste! as List) _t(t)];

  late final List<Einsatzort> orte = [
    for (final o in (_j['orte']! as List).cast<_Json>())
      Einsatzort(id: o['id'] as String, haus: o['haus'] as String, zeichen: o['zeichen'] as String, name: _t(o['name']), auftrag: _t(o['auftrag']), gut: _t(o['gut']), schlecht: _t(o['schlecht'])),
  ];

  static const _anlass = {Anlass.siegLaterne: 'sieg_laterne', Anlass.siegMaulwurf: 'sieg_maulwurf'};
  late final Map<Anlass, List<String>> _zentrale = {for (final a in Anlass.values) a: _texte((_j['zentrale']! as Map)[_anlass[a] ?? a.name])};

  /// Was die Zentrale zu [a] sagt. [nr] zählt durch, damit sich in einem Spiel nichts wiederholt.
  String zentrale(Anlass a, int nr) => _zentrale[a]![nr % _zentrale[a]!.length];

  late final List<String> nachfragen = _texte(_j['nachfragen']);

  /// Vier Gesichter mehr für große Runden.
  late final Map<String, ({String name, LookDef look})> leute = {
    for (final p in (_j['leute']! as List).cast<_Json>()) p['id']! as String: (name: _t(p['name']), look: LookDef.fromJson(p['look']! as _Json)),
  };

  /// Woran zwei Geräte merken, dass sie dieselben Orte haben.
  String get fassung => '${orte.length}.${nachfragen.length}';
}

/// Die Stammgäste vom Spieltisch und die vier dazu, damit zwölf ein eigenes Gesicht haben.
class Grossetafel extends Alibivorrat {
  Grossetafel(Alibivorrat acht, Maulwurfvorrat vier) : _alle = {...acht.leute, ...vier.leute}, super(const {}, vier.sprache);
  final Map<String, ({String name, LookDef look})> _alle;

  @override
  Map<String, ({String name, LookDef look})> get leute => _alle;
}
