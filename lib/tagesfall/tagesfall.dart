import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../l10n/sprache.dart';

/// Eine der drei befragten Personen eines [Kurzfall].
typedef Kurzzeuge = ({String name, String beschreibung, String aussage, LookDef look});

/// Ein kurzer Fall für zwei Minuten: ein Absatz, drei Aussagen, und eine davon kann nicht stimmen.
class Kurzfall {
  const Kurzfall({
    required this.id,
    required this.titel,
    required this.ort,
    required this.text,
    required this.frage,
    required this.personen,
    required this.loesung,
    required this.tipp,
    required this.erklaerung,
  });

  final String id;
  final String titel;
  final String ort;
  final String text;
  final String frage;
  final List<Kurzzeuge> personen;

  /// Platz der gesuchten Person in [personen].
  final int loesung;

  /// Hinweis nach dem ersten falschen Verdacht.
  final String tipp;
  final String erklaerung;

  static Kurzfall ausJson(Map<String, Object?> j) => Kurzfall(
        id: j['id'] as String,
        titel: j['titel'] as String,
        ort: j['untertitel'] as String,
        text: j['text'] as String,
        frage: j['frage'] as String,
        personen: [
          for (final p in (j['personen'] as List).cast<Map<String, Object?>>())
            (
              name: p['name'] as String,
              beschreibung: p['beschreibung'] as String,
              aussage: p['behauptung'] as String,
              look: LookDef.fromJson((p['look'] as Map).cast<String, dynamic>()),
            ),
        ],
        loesung: j['loesung'] as int,
        tipp: j['tipp'] as String,
        erklaerung: j['erklaerung'] as String,
      );
}

/// „Fall des Tages“: Jeder Kalendertag hat seinen Fall, für alle denselben. Der Tag zählt reihum
/// durch `content/tagesfall/faelle.json`; neue Fälle kommen hinten dran.
abstract final class Tagesfall {
  static const datei = 'content/tagesfall/faelle.json';

  /// So viele Tage zurück lässt sich ein verpasster Fall nachholen.
  static const rueckblick = 6;

  /// Die Uhr; Tests stellen sie.
  static DateTime Function() jetzt = DateTime.now;

  /// Jeder Wochentag hat seinen Raum und damit seine Farbe: Akte und Bild der Kulisse.
  static const _raeume = [('sendeschluss', 4), ('ravensmoor', 4), ('blue_palm', 2), ('nachtexpress', 3), ('abendfrieden', 2), ('schlosskeller', 3), ('siegel', 3)];

  static (String, int) raum(DateTime tag) => _raeume[tag.weekday - 1];

  /// Tag null der Zählung.
  static final _beginn = DateTime.utc(2026, 12, 23);

  static Future<List<Kurzfall>> laden([AssetBundle? bundle]) async {
    final j = jsonDecode(await inhalte(bundle ?? rootBundle).loadString(datei)) as Map<String, Object?>;
    return [for (final f in (j['faelle'] as List).cast<Map<String, Object?>>()) Kurzfall.ausJson(f)];
  }

  static DateTime get heute => _tag(jetzt());

  /// Der Kalendertag ohne Uhrzeit, in Weltzeit gerechnet: So bringt keine Zeitumstellung die Zählung durcheinander.
  static DateTime _tag(DateTime d) => DateTime.utc(d.year, d.month, d.day);

  static DateTime vor(int tage) => heute.subtract(Duration(days: tage));

  /// Kennung eines Tages, wie sie der `MetaStore` ablegt (`2027-01-31`).
  static String kennung(DateTime tag) => _tag(tag).toIso8601String().substring(0, 10);

  /// Der Tag zu [kennung]; `null`, wenn es kein Tag ist, in der Zukunft liegt oder schon zu lange her ist.
  static DateTime? ausKennung(String? kennung) {
    final t = kennung == null ? null : DateTime.tryParse(kennung);
    if (t == null) return null;
    final tag = _tag(t), her = heute.difference(tag).inDays;
    return her < 0 || her > rueckblick ? null : tag;
  }

  /// Der Fall des Tages [tag]. Ist er schon gespielt ([gespielt] ist seine Kennung), bleibt es dieser
  /// Fall, auch wenn die Liste seitdem länger geworden ist.
  static Kurzfall fuer(List<Kurzfall> alle, DateTime tag, {String? gespielt}) =>
      alle.where((f) => f.id == gespielt).firstOrNull ?? alle[_tag(tag).difference(_beginn).inDays % alle.length];
}
