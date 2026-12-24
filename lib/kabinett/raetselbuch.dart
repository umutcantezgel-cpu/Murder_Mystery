import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle, rootBundle;

import '../ermittlung/laden.dart';
import 'spieltisch.dart' show Geschichtskarte;
import 'stand.dart';

/// Alle Rätsel der Geschichte, nach Art sortiert (`content/ermittlung/raetsel.json`, geschrieben von
/// `tool/ermittlung/bauen.py`). So muss für den Schrank kein einziges Kapitel gelesen werden.
class Raetselbuch {
  Raetselbuch(this.kapitel, Map<String, Object?> j, String sprache) {
    for (final id in kapitel.kapitel) {
      for (final e in (j[id] as List? ?? const []).cast<List<Object?>>()) {
        final art = e[1]! as String;
        (_nachArt[art] ??= []).add(Geschichtskarte(id, e[0]! as String, art, e[sprache == 'de' ? 2 : 3]! as String));
      }
    }
  }

  static Future<Raetselbuch> laden(String sprache, [AssetBundle? bundle]) async {
    final (kapitel, text) = await (Ermittlungen.verzeichnis(bundle), (bundle ?? rootBundle).loadString('content/ermittlung/raetsel.json')).wait;
    return Raetselbuch(kapitel, jsonDecode(text) as Map<String, Object?>, sprache);
  }

  final Ermittlungen kapitel;
  final _nachArt = <String, List<Geschichtskarte>>{};

  List<Geschichtskarte> von(String art) => _nachArt[art] ?? const [];
  int get gesamt => _nachArt.values.fold(0, (n, l) => n + l.length);

  /// Wie viele Karten dieser Art einen Stempel haben.
  int gestempelt(Kabinettstand stand, String art) => von(art).where((k) => stand.stempel.containsKey(k.kennung)).length;
}
