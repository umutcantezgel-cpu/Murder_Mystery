import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

typedef _Json = Map<String, dynamic>;

/// Ein Ort, an dem alle gewesen sein wollen, mit acht Aufgaben, die man dort hatte.
class Ort {
  const Ort(this.id, this.zeichen, this.farbe, this.wo, this.name, this.rollen);
  final String id, zeichen;
  final Color farbe;

  /// Wie in „Du warst im Zirkus“ und wie auf der Eintrittskarte: „Der Zirkus“.
  final String wo, name;
  final List<String> rollen;
}

/// Was gezeichnet wird: Das Thema kennen alle.
class Motivthema {
  const Motivthema(this.thema, this.motive);
  final String thema;
  final List<String> motive;
}

enum Kartenart { frage, mach, drei }

/// Eine Karte aus dem Verhör.
typedef Fragekarte = ({Kartenart art, String text});

/// Alles, was am Tisch gesagt wird. Kommt aus `content/alibi/vorrat.json` (geschrieben in `tool/alibi/`).
class Alibivorrat {
  Alibivorrat(this._j, this.sprache);

  static Future<Alibivorrat> laden(String sprache, [AssetBundle? bundle]) async =>
      Alibivorrat(jsonDecode(await (bundle ?? rootBundle).loadString('content/alibi/vorrat.json')) as _Json, sprache);

  final _Json _j;
  final String sprache;

  String _t(Object? text) => (text! as Map)[sprache == 'de' ? 'de' : 'en'] as String;
  static Color _farbe(String hex) => Color(0xFF000000 | int.parse(hex.substring(1), radix: 16));
  List<String> _texte(Object? liste) => [for (final t in liste! as List) _t(t)];

  /// Die Gesichter am Tisch, höchstens so viele spielen mit.
  late final Map<String, ({String name, LookDef look})> leute = {
    for (final p in (_j['leute']! as List).cast<_Json>()) p['id']! as String: (name: _t(p['name']), look: LookDef.fromJson(p['look']! as _Json)),
  };

  /// Je zwei hintereinander sind Nachbarn ([nachbar]).
  late final List<Ort> orte = [
    for (final o in (_j['orte']! as List).cast<_Json>()) Ort(o['id'] as String, o['zeichen'] as String, _farbe(o['farbe'] as String), _t(o['wo']), _t(o['name']), _texte(o['rollen'])),
  ];

  /// So ähnlich, dass man eine Weile aneinander vorbeiredet.
  int nachbar(int ort) => ort ^ 1;

  late final Map<Kartenart, List<String>> fragen = {for (final a in Kartenart.values) a: _texte((_j['fragen']! as Map)[a.name])};

  late final List<Motivthema> motive = [for (final m in (_j['motive']! as List).cast<_Json>()) Motivthema(_t(m['thema']), _texte(m['motive']))];

  List<String> protokoll(String art) => _texte((_j['protokoll']! as Map)[art]);

  late final Map<String, ({String name, String fuer})> titel = {
    for (final t in (_j['titel']! as List).cast<_Json>()) t['id']! as String: (name: _t(t['name']), fuer: _t(t['fuer'])),
  };
}
