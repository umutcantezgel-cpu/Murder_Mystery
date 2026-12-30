import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../alibi/vorrat.dart';
import '../augenzeuge/vorrat.dart';
import '../butler/vorrat.dart';
import '../geruecht/vorrat.dart';
import '../gesucht/gemeinsam/tisch.dart' show Fahndungstisch;
import '../gesucht/vorrat.dart';
import '../hotel/gemeinsam/tisch.dart' show Gaestetisch;
import '../hotel/vorrat.dart';
import '../kabinett/werkstatt.dart';
import '../unruh/vorrat.dart';
import 'nummer.dart';
import 'tisch.dart';
import 'vorhang/staffel.dart';

typedef _Json = Map<String, dynamic>;

/// Philomena Samt sagt die Nummern an, seit der eigentliche Ansager einmal zu spät kam.
const philomena = LookDef(coat: '#2F6F73', skin: '#F0C9A4', hair: '#A4472E', gender: 'w', hat: 'top', clothing: 'Frack mit Weste und Fliege');

/// Alle Worte zum bunten Abend, dazu die Vorräte der großen Spiele. Die eigenen Texte kommen aus
/// `content/bunterabend/` (geschrieben in `tool/bunterabend/`).
class Bunterabendvorrat {
  Bunterabendvorrat(this._j, {required this.alibi, required this.zeugen, required this.werkstatt, required this.unruh, required this.geruecht, required this.gesucht, required this.hotel, required this.butler, required this.staffel, required this.sprache});

  static Future<Bunterabendvorrat> laden(String sprache, [AssetBundle? bundle]) async {
    final b = bundle ?? rootBundle;
    // Mehr als neun auf einmal kann Dart nicht erwarten.
    final ((j, s, alibi, zeugen, werkstatt, unruh, geruecht, gesucht, butler), hotel) = await ((b.loadString('content/bunterabend/vorrat.json'), b.loadString('content/bunterabend/staffel.json'), Alibivorrat.laden(sprache, b), Zeugenvorrat.laden(sprache, b), Werkstatt.laden(sprache, b), Unruhvorrat.laden(sprache, b), Geruechtvorrat.laden(sprache, b), Gesuchtvorrat.laden(sprache, b), Butlervorrat.laden(sprache, b)).wait, Hotelvorrat.laden(sprache, b)).wait;
    return Bunterabendvorrat(jsonDecode(j) as _Json, alibi: alibi, zeugen: zeugen, werkstatt: werkstatt, unruh: unruh, geruecht: geruecht, gesucht: gesucht, hotel: hotel, butler: butler, staffel: Staffel(jsonDecode(s) as _Json, sprache), sprache: sprache);
  }

  final _Json _j;
  final Alibivorrat alibi;
  final Zeugenvorrat zeugen;
  final Werkstatt werkstatt;
  final Unruhvorrat unruh;
  final Geruechtvorrat geruecht;
  final Gesuchtvorrat gesucht;
  final Hotelvorrat hotel;
  final Butlervorrat butler;
  final Staffel staffel;
  final String sprache;

  List<String> _texte(Object? liste) => [for (final t in liste! as List) (t as Map)[sprache == 'de' ? 'de' : 'en'] as String];
  String _einer(String wo, String kopf, int saat) {
    final alle = _texte((_j[wo]! as Map)[kopf]);
    return alle[saat % alle.length];
  }

  late final List<String> fragen = _texte(_j['fragen']);
  late final Buntvorrat regeln = Buntvorrat(alibi: alibi, zeugen: zeugen, frische: werkstatt.frische, geruecht: geruecht.fassung, gesucht: Fahndungstisch.fassungVon(gesucht), hotel: Gaestetisch.regeln(hotel), fragen: fragen.length, faelle: [for (final f in staffel.folgen) f.regel]);

  String ansage(Nummernart n, int saat) => _einer('ansagen', n.name, saat);
  String eroeffnung(int saat) => _einer('ansagen', 'eroeffnung', saat);
  String umgestellt(int saat) => _einer('ansagen', 'umgestellt', saat);
  String letzte(int saat) => _einer('ansagen', 'letzte', saat);

  /// Was Philomena zum Punktestand sagt: [wie] ist `fuehrt`, `knapp`, `wechsel` oder `schluss`.
  String tafel(String wie, int saat, String wer) => _einer('tafel', wie, saat).replaceAll('{wer}', wer);
}
