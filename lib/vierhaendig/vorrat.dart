import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle, rootBundle;

import '../l10n/sprache.dart';
import '../rueckwaerts/aufgabe.dart' show Art;
import '../rueckwaerts/vorrat.dart' show Nachtvorrat;

/// Wer etwas an den Rand geschrieben hat: Lenz mit Bleistift, Marlies in Himmelblau.
enum Randhand { lenz, marlies }

/// Mit [spaeter]: Tinte, die auf den alten Seiten vom Sendeschluss erst steht, wenn Marlies alles gesagt hat.
typedef Randzeile = ({Randhand hand, String text, bool spaeter});

/// Was man in einem heutigen Fall selbst darunterschreiben kann, und was Marlies dazu meint.
typedef Randantwort = ({String text, String dann});

/// Eine Stelle in einem langen Kapitel, an der ein Mensch allein nicht weiterkommt. Dahinter steckt eine Seite des
/// Dienstbuchs, an deren Rand jemand geschrieben hat.
class Handstelle {
  Handstelle._(this.kapitel, Map<String, Object?> j, String Function(Object?) t)
    : ding = j['ding']! as String,
      art = Art.values.byName(j['art']! as String),
      stufe = j['stufe']! as int,
      hilft = j['hilft']! as String,
      name = t(j['name']),
      anlass = t(j['anlass']),
      _rand = [for (final z in j['rand']! as List) (hand: (z as List).first == 'L' ? Randhand.lenz : Randhand.marlies, text: t(z.sublist(1)), spaeter: z.first == 'S')],
      antworten = [for (final a in j['antworten'] as List? ?? const []) (text: t((a as Map)['text']), dann: t(a['dann']))];

  final String kapitel;

  /// Möbel auf der Karte, an dem es klemmt.
  final String ding;
  final Art art;
  final int stufe;

  /// Wer aus dem Kapitel mit anpackt, wenn man allein spielt.
  final String hilft;
  final String name, anlass;
  final List<Randzeile> _rand;

  /// In diesem Kapitel sagt Marlies, was sie sechzig Jahre lang nicht gesagt hat.
  static const gestaendnis = 'geschichte_07';

  /// Was am Rand zu lesen ist, vor und nach dem Geständnis.
  List<Randzeile> rand({required bool gestanden}) => [for (final z in _rand) if (gestanden || !z.spaeter) z];

  /// Drei in heutigen Fällen, in alten keine.
  final List<Randantwort> antworten;
}

/// Alle Stellen in einer Sprache, geschrieben in `tool/vierhaendig/`.
class Haendevorrat {
  Haendevorrat(Map<String, Object?> j, String sprache)
    : stellen = {
        for (final e in j.entries) e.key: Handstelle._(e.key, e.value! as Map<String, Object?>, (paar) => (paar! as List)[sprache == 'de' ? 0 : 1] as String),
      };

  /// Kapitel → Stelle, in der Reihenfolge der Geschichte.
  final Map<String, Handstelle> stellen;

  static Future<Haendevorrat> laden([AssetBundle? bundle]) async =>
      Haendevorrat(jsonDecode(await (bundle ?? rootBundle).loadString('content/vierhaendig/vorrat.json')) as Map<String, Object?>, sprache.value);

  /// Was ein Kapitel davon braucht. Fehlt etwas, geht es ohne: Daran soll kein Kapitel scheitern.
  static Future<(Handstelle, Nachtvorrat)?> zu(String kapitel, [AssetBundle? bundle]) async {
    try {
      final stelle = (await laden(bundle)).stellen[kapitel];
      return stelle == null ? null : (stelle, await Nachtvorrat.laden(sprache.value, bundle));
    } on Object {
      return null;
    }
  }
}
