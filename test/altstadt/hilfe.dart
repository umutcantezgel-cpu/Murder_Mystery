import 'dart:convert';
import 'dart:io';

import 'package:mordakte/altstadt/kanal.dart';
import 'package:mordakte/altstadt/leben.dart';
import 'package:mordakte/altstadt/stadt.dart';
import 'package:mordakte/altstadt/stand.dart';

Map<String, Object?> _lies(String pfad) => (jsonDecode(File(pfad).readAsStringSync()) as Map).cast();

Stadt stadtInhalt([String sprache = 'de']) => Stadt(_lies(sprache == 'de' ? 'content/altstadt/stadt.json' : 'content/altstadt/$sprache/stadt.json'));

List<String> alleAuftraege() => (_lies('content/beschattung/index.json')['auftraege']! as List).cast();

/// Je Auftrag, bei dem es etwas zu entscheiden gibt, seine Antworten.
List<List<String>> entscheidungen() => [
  for (final a in _lies('content/beschattung/auftraege.json')['auftraege']! as List)
    if ((a as Map)['wahl'] case final Map w) [for (final o in w['optionen'] as List) (o as Map)['id'] as String],
];

Stadtsprueche get _sprueche => Stadtsprueche(
  fallAnnehmen: 'annehmen', fallFangAn: (n) => 'Fang bei $n an', fallGesehen: (du) => 'gesehen {zeit}', fallWoWaren: (du) => 'wo {zeit}', fallSieWaren: (du) => 'beschuldigen', fallSicher: (alles) => 'sicher', fallJa: (du) => 'ja', fallNochNicht: 'noch nicht',
  fallSpurAuftrag: 'Was liegt hier?', fallZuHause: 'zu Hause', fallWartet: 'wartet', und: 'und',
  helfen: 'helfen', zeigen: 'zeigen', gehen: 'gehen', annehmen: 'annehmen', spaeter: 'später', gehoertIhnen: 'gehört', keineZeit: 'keine Zeit', abwinken: ['nein'],
  schach: 'Schach?', schachWeiter: 'weiter?', schachheft: 'Heft?', boule: 'Boule?', bouleWeiter: 'Boule weiter?');

/// Ein Leben, in dem alle Aufträge erledigt sind; entschieden wurde immer
/// für die Antwort [wahl].
Stadtleben neuesLeben(Stadt stadt, {Stadtstand? stand, int wahl = 0, bool auftraege = true}) => Stadtleben(
  stadt,
  stand ?? Stadtstand(),
  auftragsMerker: {if (auftraege) for (final e in entscheidungen()) e[wahl % e.length]},
  auftraege: {if (auftraege) ...alleAuftraege()},
  kanal: Kanal(_lies('content/altstadt/kanal.json')),
  sprueche: _sprueche,
);
