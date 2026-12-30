import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/services.dart';

import '../l10n/sprache.dart';

/// Eine Rückseite: Bruno Kolbs Fundstück und drei Leute, die so etwas vermissen.
class Kalenderfund {
  const Kalenderfund({required this.nr, required this.bild, required this.titel, required this.text, required this.leute, required this.richtig, required this.warum});

  final int nr;

  /// Name aus `fundstuecke`.
  final String bild;
  final String titel, text, warum;

  /// Kennung aus der Altstadt und was die Person dazu sagt.
  final List<({String wer, String text})> leute;

  /// Stelle in [leute].
  final int richtig;
}

/// Alles, was auf den Blättern steht (`content/kalender/blaetter.json`, geschrieben in `tool/kalender/`).
class Kalenderblaetter {
  Kalenderblaetter(Map<String, dynamic> j, String sprache) {
    final s = sprache == 'de' ? 'de' : 'en';
    String t(Object? o) => (o! as Map)[s] as String;
    sprueche = [for (final x in j['sprueche'] as List) t(x)];
    funde = [
      for (final (i, f) in (j['funde'] as List).cast<Map<String, dynamic>>().indexed)
        () {
          // Im Drehbuch steht die richtige Person oft vorn; auf dem Blatt soll die Stelle nichts verraten.
          final reihe = [0, 1, 2]..shuffle(math.Random(i * 31 + 5));
          final leute = (f['leute'] as List).cast<Map<String, dynamic>>();
          return Kalenderfund(
            nr: i,
            bild: f['bild'] as String,
            titel: t(f['titel']),
            text: t(f['text']),
            warum: t(f['warum']),
            leute: [for (final n in reihe) (wer: leute[n]['wer'] as String, text: t(leute[n]))],
            richtig: reihe.indexOf(f['richtig'] as int),
          );
        }(),
    ];
  }

  late final List<Kalenderfund> funde;
  late final List<String> sprueche;

  /// Der Spruch auf der Vorderseite, für alle derselbe.
  String spruch(DateTime tag) => sprueche[DateTime.utc(tag.year, tag.month, tag.day).difference(DateTime.utc(2026)).inDays % sprueche.length];

  static final Map<String, Kalenderblaetter> _gelesen = {};
  static Kalenderblaetter? get da => _gelesen[sprache.value];

  static Future<Kalenderblaetter> laden([AssetBundle? bundle]) async {
    final s = sprache.value;
    return _gelesen[s] ??= Kalenderblaetter(jsonDecode(await (bundle ?? rootBundle).loadString('content/kalender/blaetter.json')) as Map<String, dynamic>, s);
  }
}
