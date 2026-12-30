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
    this.frei = false,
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

  /// Steht für sich und ist von Anfang an offen: Wer ihn spielt, braucht nichts davor, und nichts danach wartet auf ihn.
  final bool frei;

  /// Kennungen der geschriebenen Kapitel in Spielfolge.
  final List<GeschichteKapitel> kapitel;

  /// Das nächste ungelöste Kapitel dieses Teils.
  GeschichteKapitel? naechstes(MetaStore m) => kapitel.where((k) => m.ermittlungFertig(k.id) == null).firstOrNull;

  bool fertig(MetaStore m) => kapitel.isNotEmpty && kapitel.every((k) => m.ermittlungFertig(k.id) != null);
  int geschafft(MetaStore m) => kapitel.where((k) => m.ermittlungFertig(k.id) != null).length;

  /// Minuten aller Kapitel dieses Teils.
  int get minuten => kapitel.fold(0, (a, k) => a + k.minuten);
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

  /// Die Teile der Reihe, ohne was für sich steht.
  List<GeschichteTeil> get reihe => [for (final t in teile) if (!t.frei) t];

  /// Das nächste offene Kapitel; `null`, wenn alles Geschriebene gelöst ist. Erst kommt die Reihe, dann, was für sich steht.
  /// Ist davon etwas angefangen und in der Reihe gerade nichts, geht es dort weiter.
  GeschichteKapitel? naechstes(MetaStore m) {
    GeschichteKapitel? erstes(bool frei) => teile.where((t) => t.frei == frei).map((t) => t.naechstes(m)).nonNulls.firstOrNull;
    final reihe = erstes(false);
    if (reihe == null) return erstes(true);
    if (m.ermittlungsStand(reihe.id) != null) return reihe;
    return teile.where((t) => t.frei).map((t) => t.naechstes(m)).nonNulls.where((k) => m.ermittlungsStand(k.id) != null).firstOrNull ?? reihe;
  }

  /// Ein Kapitel ist offen, sobald alle davor gelöst sind; in einem freien Teil zählen nur dessen eigene.
  bool offen(MetaStore m, String id) {
    final frei = teile.any((t) => t.frei && t.kapitel.any((k) => k.id == id));
    for (final k in [for (final t in teile) if (frei ? t.kapitel.any((k) => k.id == id) : !t.frei) ...t.kapitel]) {
      if (k.id == id) return true;
      if (m.ermittlungFertig(k.id) == null) return false;
    }
    return false;
  }

  bool teilOffen(MetaStore m, GeschichteTeil t) => t.kapitel.isNotEmpty && offen(m, t.kapitel.first.id);

  static Future<Geschichte> laden([AssetBundle? bundle]) async {
    final b = inhalte(bundle ?? rootBundle);
    Future<Map<String, Object?>> lies(String p) async => jsonDecode(await b.loadString(p)) as Map<String, Object?>;
    final (j, index) = await (lies(datei), lies(_index)).wait;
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
        frei: t['frei'] == true,
        kapitel: [for (final id in ids) kapitelVon(id)],
      ));
    }
    return Geschichte(titel: j['titel'] as String, untertitel: j['untertitel'] as String, text: j['text'] as String, teile: aus);
  }
}
