import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

/// Emmerich Leise, seit einundzwanzig Jahren Nachtportier.
const herrLeise = LookDef(coat: '#8A2433', skin: '#EBC09C', hair: '#8C8A86', gender: 'm', hat: 'cap', headColor: '#7A1F2C', build: 'small', clothing: 'Weinrote Uniform', feature: 'Schnurrbart');

/// Die Köchin. Wie sie heißt, sagt er nicht.
const dieKoechin = LookDef(coat: '#E9E2D4', skin: '#E6B58E', hair: '#8A5230', gender: 'w', hat: 'bun', clothing: 'Weiße Schürze über blauem Kleid');

/// Was Herr Leise auf eine Frage sagt.
enum Antwort { ja, nein, egal }

/// Eine Frage, die man ihm stellen kann.
class Frage {
  const Frage({required this.antwort, required this.text, this.dazu, this.fund, this.nach = const []});
  final Antwort antwort;
  final String text;

  /// Was ihm dazu noch herausrutscht.
  final String? dazu;

  /// Der Fund, der damit im Gästebuch steht.
  final int? fund;

  /// Erst mit diesen Funden kommt man auf die Frage.
  final List<int> nach;
}

class Thema {
  const Thema(this.name, this.fragen);
  final String name;
  final List<Frage> fragen;
}

/// Ein Zimmer und seine Geschichte.
class Zimmer {
  Zimmer({required this.nummer, required this.titel, required this.raetsel, required this.loesung, required this.funde, required this.winke, required this.themen, required this.richtig, required this.falsch});

  /// Beginnt bei eins, wie am Schlüsselanhänger.
  final int nummer;
  final String titel, raetsel, loesung, richtig;
  final List<String> funde, winke;
  final List<Thema> themen;

  /// Falsche Erklärungen, jede mit dem, was Herr Leise dazu sagt.
  final List<({String text, String antwort})> falsch;

  late final List<Frage> fragen = [for (final t in themen) ...t.fragen];
}

/// Was er von sich erzählt.
typedef Nachtkapitel = ({String titel, List<String> absaetze});

/// Alle Geschichten. Kommt aus `content/hotel/zimmer.json` (geschrieben in `tool/hotel/`).
class Hotelvorrat {
  Hotelvorrat(Map<String, dynamic> j, String sprache) {
    final s = sprache == 'de' ? 'de' : 'en';
    String t(Object? o) => (o! as Map)[s] as String;
    List<String> alle(Object? o) => [for (final x in o! as List) t(x)];
    zimmer = [
      for (final (i, r) in (j['zimmer'] as List).cast<Map<String, dynamic>>().indexed)
        Zimmer(
          nummer: i + 1,
          titel: t(r['titel']),
          raetsel: t(r['raetsel']),
          loesung: t(r['loesung']),
          funde: alle(r['funde']),
          winke: alle(r['winke']),
          richtig: t(r['richtig']),
          falsch: [for (final f in (r['falsch'] as List).cast<Map<String, dynamic>>()) (text: t(f['text']), antwort: t(f['antwort']))],
          themen: [
            for (final h in (r['themen'] as List).cast<Map<String, dynamic>>())
              Thema(t(h['name']), [
                for (final f in (h['fragen'] as List).cast<Map<String, dynamic>>())
                  Frage(
                    antwort: switch (f['a']) { 'j' => Antwort.ja, 'n' => Antwort.nein, _ => Antwort.egal },
                    text: t(f['text']),
                    dazu: f['dazu'] == null ? null : t(f['dazu']),
                    fund: f['fund'] as int?,
                    nach: (f['nach'] as List?)?.cast<int>() ?? const [],
                  ),
              ]),
          ],
        ),
    ];
    nacht = [for (final k in (j['nacht'] as List).cast<Map<String, dynamic>>()) (titel: t(k['titel']), absaetze: ((k['text'] as Map)[s] as List).cast())];
  }

  static Future<Hotelvorrat> laden(String sprache, [AssetBundle? bundle]) async => Hotelvorrat(jsonDecode(await (bundle ?? rootBundle).loadString('content/hotel/zimmer.json')) as Map<String, dynamic>, sprache);

  late final List<Zimmer> zimmer;

  /// Je Stockwerk eines.
  late final List<Nachtkapitel> nacht;
}
