import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../puppenhaus/tage.dart';

typedef Verdacht = ({String name, String satz, LookDef look});

/// Ein Teil des Krimis: der Text und wer danach nicht mehr in Frage kommt.
typedef Krimiteil = ({String text, List<int> frei});

/// Der Krimi einer Woche. Montag geschieht etwas, bis Samstag kommt jeden Tag eine Spur, Sonntag steht die Auflösung drin.
/// Personen zählen von null an.
class Wochenkrimi {
  const Wochenkrimi({required this.montag, required this.titel, required this.frage, required this.verdaechtige, required this.teile, required this.wars});

  final DateTime montag;
  final String titel, frage;
  final List<Verdacht> verdaechtige;
  final List<Krimiteil> teile;
  final int wars;

  static const sonntag = 7;

  static DateTime montagVon(DateTime tag) => DateTime(tag.year, tag.month, tag.day - tag.weekday + 1);

  /// Unter diesem Namen steht die Woche im Spielstand.
  String get kennung => Nachtkalender.schreibe(montag);

  /// Wie viele Teile schon erschienen sind. Ist die Woche vorbei, sind es alle.
  int erschienen(DateTime heute) => montagVon(heute) == montag ? heute.weekday : sonntag;

  /// Der Tag (1 bis 6), dessen Spur diese Person entlastet hat; `null` für die, die es war.
  int? entlastetAm(int person) {
    final i = teile.indexWhere((t) => t.frei.contains(person));
    return i < 0 ? null : i + 1;
  }

  /// Der Anfang eines Teils für die Titelseite: so viele ganze Sätze, wie hineinpassen.
  String anriss(int teil, {int laenge = 130}) {
    final saetze = RegExp(r'.+?[.!?][“”]?(?=\s|$)').allMatches(teile[teil - 1].text).map((m) => m[0]!.trim());
    var aus = '';
    for (final s in saetze) {
      if (aus.isNotEmpty && aus.length + s.length > laenge) break;
      aus = aus.isEmpty ? s : '$aus $s';
    }
    return aus;
  }
}

/// Alle Krimis aus `content/zeitung/krimi.json` (geschrieben in `tool/zeitung/krimi.txt`).
class Krimivorrat {
  Krimivorrat(this._j, this.sprache);

  static Future<Krimivorrat> laden(String sprache, [AssetBundle? bundle]) async =>
      Krimivorrat((jsonDecode(await (bundle ?? rootBundle).loadString('content/zeitung/krimi.json')) as List).cast(), sprache);

  final List<Map<String, dynamic>> _j;
  final String sprache;

  int get anzahl => _j.length;

  /// Der Krimi für die Woche um den 24. Dezember und ähnliche, sonst `null`.
  Map<String, dynamic>? _festlich(DateTime montag) {
    for (final k in _j) {
      if (k['tag'] case [final int tag, final int monat]) {
        for (var i = 0; i < 7; i++) {
          final t = DateTime(montag.year, montag.month, montag.day + i);
          if (t.day == tag && t.month == monat) return k;
        }
      }
    }
    return null;
  }

  Wochenkrimi woche(DateTime tag) {
    final montag = Wochenkrimi.montagVon(tag);
    var k = _festlich(montag);
    if (k == null) {
      final reihe = [for (final k in _j) if (k['tag'] == null) k];
      // Festliche Wochen schieben die Reihe weiter, statt einen Fall zu überspringen.
      var n = 0;
      for (var m = Wochenkrimi.montagVon(Nachtkalender.erster); m.isBefore(montag); m = DateTime(m.year, m.month, m.day + 7)) {
        if (_festlich(m) == null) n++;
      }
      k = reihe[n % reihe.length];
    }
    String text(Object? o) => (o! as Map)[sprache] as String;
    return Wochenkrimi(
      montag: montag,
      titel: text(k['titel']),
      frage: text(k['frage']),
      wars: (k['wars'] as int) - 1,
      verdaechtige: [
        for (final w in (k['wer'] as List).cast<Map<String, dynamic>>())
          if (w[sprache] case [final String name, final String satz]) (name: name, satz: satz, look: LookDef.fromJson(w['look'] as Map<String, dynamic>)),
      ],
      teile: [
        for (final t in (k['teile'] as List).cast<Map<String, dynamic>>()) (text: text(t), frei: [for (final n in (t['frei'] as List?) ?? const []) (n as int) - 1]),
      ],
    );
  }
}
