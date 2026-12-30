import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:mordakte_core/mordakte_core.dart' show Kanon;

import '../l10n/sprache.dart';
import '../party/daten.dart';
import '../rueckwaerts/vorrat.dart' show Nachtvorrat;
import '../vierhaendig/vorrat.dart' show Handstelle, Haendevorrat;
import 'kapitel.dart';

/// Alles, was zum Spielen eines Kapitels nötig ist.
typedef GeladenesKapitel = ({Kapitel kapitel, PartyDaten daten, Map<String, Fakt> mitgebracht, ({String id, String titel})? danach, List<String> alle, Map<String, List<String>> folgen, (Handstelle, Nachtvorrat)? haende});

/// Die Kapitel des Spiels in Reihenfolge (`content/ermittlung/index.json`).
class Ermittlungen {
  Ermittlungen._(this.kapitel, this.bleibende, this.folgen, this._uebersicht, this._wartet);

  /// Kennungen (`ravensmoor_01`) in der Reihenfolge der Geschichte.
  final List<String> kapitel;

  /// Fakt, der mitkommt → Kapitel, in dem er steht.
  final Map<String, String> bleibende;

  /// Merker aus einer Entscheidung → spätere Kapitel, die darauf zurückkommen.
  final Map<String, List<String>> folgen;

  /// Kapitel → Titel, Untertitel und Dauer.
  final Map<String, Object?> _uebersicht;

  /// Fakt → Kapitel einer Geschichte, die noch wächst und deshalb nirgends angeboten wird (`tool/ermittlung/wartet.json`).
  final Map<String, String> _wartet;

  /// Kapitel, die noch niemand zu sehen bekommt. Nur Prüfungen lesen sie.
  Set<String> get wartende => _wartet.values.toSet();

  static Future<Ermittlungen> verzeichnis([AssetBundle? bundle]) async {
    final j = jsonDecode(await (bundle ?? rootBundle).loadString('content/ermittlung/index.json')) as Map;
    return Ermittlungen._((j['kapitel'] as List).cast<String>(), (j['bleibende'] as Map).cast<String, String>(), {
      for (final e in (j['folgen'] as Map? ?? const {}).entries) e.key as String: (e.value as List).cast<String>(),
    }, (j['uebersicht'] as Map).cast<String, Object?>(), (j['wartet'] as Map? ?? const {}).cast<String, String>());
  }

  String? danach(String id) {
    final i = kapitel.indexOf(id);
    return i < 0 || i + 1 >= kapitel.length ? null : kapitel[i + 1];
  }

  String titel(String id) {
    final t = (_uebersicht[id] as Map?)?['titel'] as Map?;
    return (t?[sprache.value] ?? t?['de'] ?? '') as String;
  }

  /// Nur der Text eines Kapitels, ohne Schauplatz.
  Future<Kapitel> lies(String id) => _lies(rootBundle, id);

  /// Nur der Schauplatz mit seinen Leuten.
  static Future<PartyDaten> ort(String akte) => _ort(rootBundle, akte);

  static Future<Kapitel> _lies(AssetBundle bundle, String id) async {
    final schnitt = id.lastIndexOf('_');
    return Kapitel(jsonDecode(await inhalte(bundle).loadString('content/ermittlung/${id.substring(0, schnitt)}/${id.substring(schnitt + 1)}.json')) as Json);
  }

  /// Lädt das Kapitel [id]. Was aus früheren Kapiteln immer im Notizbuch liegt
  /// (`braucht`) und was davon gefunden wurde (`nimmt`, laut [mitgenommen]), kommt mit.
  Future<GeladenesKapitel> lade(String id, {required Set<String> mitgenommen, AssetBundle? bundle}) async {
    final b = bundle ?? rootBundle;
    final k = await _lies(b, id);
    // Der Ort und die früheren Kapitel kommen zugleich.
    final fakten = [...k.braucht, ...k.nimmt.where(mitgenommen.contains)];
    final (daten, haende, frueher) = await (
      _ort(b, k.akte),
      Haendevorrat.zu(id, b),
      Future.wait([for (final q in {for (final f in fakten) (bleibende[f] ?? _wartet[f])!}) _lies(b, q).then((k) => MapEntry(q, k))]),
    ).wait;
    final quellen = Map.fromEntries(frueher);
    final mit = {for (final f in fakten) f: quellen[(bleibende[f] ?? _wartet[f])!]!.faktVon[f]!};
    return (kapitel: k, daten: daten, mitgebracht: mit, danach: switch (danach(id)) { null => null, final n => (id: n, titel: titel(n)) }, alle: kapitel, folgen: folgen, haende: haende);
  }

  /// Schauplatz und Personen: eine Akte oder ein eigener Ort der Geschichte
  /// (`content/ermittlung/orte/<ort>/`, etwa die Detektei).
  static Future<PartyDaten> _ort(AssetBundle roh, String akte) async {
    final b = inhalte(roh);
    Future<Json> json(String pfad) async => jsonDecode(await b.loadString(pfad)) as Json;
    final orte = (jsonDecode(await roh.loadString('content/ermittlung/index.json')) as Map)['orte'] as List? ?? const [];
    if (!orte.contains(akte)) return PartyDaten.laden(roh, fall: akte);
    final basis = 'content/ermittlung/orte/$akte';
    final [raeume, leute, setting, welt, wahrnehmung] = await Future.wait([
      for (final d in const ['raeume', 'figuren', 'setting', 'welt']) json('$basis/$d.json'),
      json('content/party/ravensmoor/wahrnehmung.json'),
    ]);
    final da = {'raeume.json': raeume, 'figuren.json': leute, 'setting.json': setting};
    // Der Kanon einer Akte kennt immer ein Opfer; hier ist es einfach die erste Person.
    final figuren = da['figuren.json']!;
    if (figuren['opfer'] == null) {
      final alle = figuren['figuren'] as List;
      da['figuren.json'] = {...figuren, 'opfer': alle.first, 'figuren': alle.sublist(1)};
    }
    // Ein Ort ohne Fall: keine Pfade, keine Zeitleiste, keine Beobachtungen.
    final leer = {
      ..._leer,
      'wahrnehmung.json': wahrnehmung,
      'fall.json': {..._leer['fall.json']!, 'settingId': akte},
    };
    return PartyDaten.aus((d) => da[d] ?? leer[d] ?? (throw StateError('Datei fehlt: $basis/$d')), await json((setting['darstellung'] as Map)['vorlage'] as String),
        fall: akte, welt: welt);
  }

  static final Map<String, Map<String, Object?>> _leer = {
    for (final d in Kanon.grunddateien) d: const {},
    'fall.json': const {'titel': '', 'untertitel': '', 'pfade': <String>[], 'kernverdaechtige': <String>[], 'simulation': false},
    'besetzung.json': const {'reihenfolge': <String>[], 'minRollen': 0, 'maxRollen': 0},
    'entscheidungen.json': const {'fakten': <Object?>[], 'entscheidungen': <Object?>[], 'regeln': <Object?>[]},
    'zeitleiste.json': const {'eintraege': <Object?>[]},
    'gegenstaende.json': const {'gegenstaende': <Object?>[]},
    'beobachtungen.json': const {'beobachtungen': <Object?>[]},
    'texte/index.json': const {'dateien': <Object?>[]},
  };
}
