import 'dart:convert';

import 'package:flutter/services.dart';

/// Wie ein Begriff verraten wird.
enum Fachart {
  erklaeren,
  vormachen,
  geraeusche,
  mienen,

  /// Jede Person sagt genau ein Wort. Nur im Hut.
  einwort,
}

/// Eine Schublade voller Begriffe.
class Fach {
  const Fach({required this.id, required this.art, required this.name, required this.text, required this.begriffe});
  final String id, name, text;
  final Fachart art;
  final List<String> begriffe;
}

/// Alle Begriffe. Kommt aus `content/gesucht/vorrat.json` (geschrieben in `tool/gesucht/`).
class Gesuchtvorrat {
  Gesuchtvorrat(Map<String, dynamic> j, String sprache) {
    final s = sprache == 'de' ? 'de' : 'en';
    List<String> zeilen(String was) => [for (final z in j[was] as List) (z as Map)[s] as String];
    faecher = [
      for (final Map f in (j['faecher'] as List).cast())
        Fach(
          id: f['id'] as String,
          art: const {'e': Fachart.erklaeren, 'v': Fachart.vormachen, 'g': Fachart.geraeusche, 'm': Fachart.mienen}[f['art']]!,
          name: (f['name'] as Map)[s] as String,
          text: (f['text'] as Map)[s] as String,
          begriffe: ((f['begriffe'] as Map)[s] as List).cast(),
        ),
    ];
    auftraege = zeilen('auftraege');
    zuletzt = zeilen('zuletzt');
    belohnung = zeilen('belohnung');
    anstoesse = zeilen('anstoesse');
    vorschriften = zeilen('vorschriften');
  }

  late final List<Fach> faecher;

  /// Gelten eine Runde lang, nur in Fächern, in denen geredet wird.
  late final List<String> auftraege;

  /// Zeilen für den Steckbrief der Gewinner.
  late final List<String> zuletzt, belohnung;

  /// Kleine Schubser für alle, denen für den Hut nichts einfällt.
  late final List<String> anstoesse;

  /// Wie jemand reden muss, wenn alle das Wort auf dem eigenen Gerät sehen. Für jede Person eine andere.
  late final List<String> vorschriften;

  static Future<Gesuchtvorrat> laden(String sprache, [AssetBundle? bundle]) async =>
      Gesuchtvorrat(jsonDecode(await (bundle ?? rootBundle).loadString('content/gesucht/vorrat.json')) as Map<String, dynamic>, sprache);
}
