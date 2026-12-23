import 'dart:convert';

import 'package:flutter/services.dart';

import '../l10n/sprache.dart';
import '../meta/meta_store.dart';

/// Ein Teil der großen Geschichte: Prolog, eine Akte oder das Finale.
class GeschichteTeil {
  const GeschichteTeil({
    required this.id,
    required this.titel,
    required this.untertitel,
    required this.datum,
    required this.text,
    required this.bild,
    required this.kapitel,
    this.akte,
  });

  final String id;
  final String titel;
  final String untertitel;
  final String datum;
  final String text;

  /// Kennung des Schattenrisses.
  final String bild;

  /// Die Akte, deren Abend dazugehört; Prolog und Finale haben keine.
  final String? akte;

  /// Kennungen der geschriebenen Kapitel in Spielfolge.
  final List<GeschichteKapitel> kapitel;

  bool fertig(MetaStore m) => kapitel.isNotEmpty && kapitel.every((k) => m.ermittlungFertig(k.id) != null);
  int geschafft(MetaStore m) => kapitel.where((k) => m.ermittlungFertig(k.id) != null).length;
}

/// Was die Übersicht von einem Kapitel wissen muss.
typedef GeschichteKapitel = ({String id, String titel, String untertitel, int minuten});

/// Die große Geschichte „Die andere Hälfte“: alle Teile in Spielfolge, aus
/// `content/geschichte/geschichte.json` und den gebauten Kapiteln.
class Geschichte {
  const Geschichte({required this.titel, required this.untertitel, required this.text, required this.teile});

  final String titel;
  final String untertitel;
  final String text;
  final List<GeschichteTeil> teile;

  static const datei = 'content/geschichte/geschichte.json';
  static const _index = 'content/ermittlung/index.json';

  /// Alle Kapitel in Spielfolge.
  List<GeschichteKapitel> get kapitel => [for (final t in teile) ...t.kapitel];

  /// Das nächste offene Kapitel; `null`, wenn alles Geschriebene gelöst ist.
  GeschichteKapitel? naechstes(MetaStore m) => kapitel.where((k) => m.ermittlungFertig(k.id) == null).firstOrNull;

  /// Ein Kapitel ist offen, sobald alle davor gelöst sind.
  bool offen(MetaStore m, String id) {
    for (final k in kapitel) {
      if (k.id == id) return true;
      if (m.ermittlungFertig(k.id) == null) return false;
    }
    return false;
  }

  bool teilOffen(MetaStore m, GeschichteTeil t) => t.kapitel.isNotEmpty && offen(m, t.kapitel.first.id);

  /// Minuten aller geschriebenen Kapitel.
  int get minuten => kapitel.fold(0, (a, k) => a + k.minuten);

  static Future<Geschichte> laden([AssetBundle? bundle]) async {
    final b = inhalte(bundle ?? rootBundle);
    Future<Map<String, Object?>> lies(String p) async => jsonDecode(await b.loadString(p)) as Map<String, Object?>;
    final j = await lies(datei);
    final index = await lies(_index);
    final alle = (index['kapitel'] as List).cast<String>();
    final uebersicht = (index['uebersicht'] as Map).cast<String, Object?>();
    GeschichteKapitel kapitelVon(String id) {
      final k = uebersicht[id] as Map;
      String wort(String feld) => ((k[feld] as Map)[sprache.value] ?? (k[feld] as Map)['de']) as String;
      return (id: id, titel: wort('titel'), untertitel: wort('untertitel'), minuten: k['minuten'] as int);
    }

    String akteVon(String id) => id.substring(0, id.lastIndexOf('_'));
    // Einzeln genannte Kapitel gehören nur dorthin, der Rest ihrer Akte an die Stelle der Akte.
    final teile = (j['teile'] as List).cast<Map<String, Object?>>();
    final einzeln = {for (final t in teile) ...(t['kapitel'] as List).cast<String>()};
    final aus = <GeschichteTeil>[];
    for (final t in teile) {
      final ids = [
        for (final name in (t['kapitel'] as List).cast<String>())
          if (alle.contains(name)) name else ...alle.where((id) => akteVon(id) == name && !einzeln.contains(id)),
      ];
      aus.add(GeschichteTeil(
        id: t['id'] as String,
        titel: t['titel'] as String,
        untertitel: t['untertitel'] as String,
        datum: t['datum'] as String,
        text: t['text'] as String,
        bild: t['bild'] as String,
        akte: t['akte'] as String?,
        kapitel: [for (final id in ids) kapitelVon(id)],
      ));
    }
    return Geschichte(titel: j['titel'] as String, untertitel: j['untertitel'] as String, text: j['text'] as String, teile: aus);
  }
}
