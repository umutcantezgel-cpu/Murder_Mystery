// Zettel unter dem Tisch: heimlich bis zur Auflösung, höchstens drei je Runde, nie freier Text.
import 'dart:convert';

import 'package:mordakte_core/mordakte_core.dart';
import 'package:mordakte_core/runden.dart';
import 'package:test/test.dart';

import '../party/kanon_hilfe.dart';

final _texte = Texte(kanon, Textsammlung.lade((p) => leseJson('$repoWurzel/content/party/schlosskeller/$p')));

ProtokollRaum _raum() => ProtokollRaum(
  SchlosskellerRaum(
    raumCode: 'ABCD', kanon: kanon, texte: _texte,
    fallCode: FallCode.fuerPfad('ahmet', kanon.pfade), salz: 'zettel-salz', zettel: true,
  ),
);

Matcher _fehler(String code) => throwsA(isA<PartyRaumFehler>().having((e) => e.code, 'code', code));

void main() {
  late ProtokollRaum r;
  late String figur, ort;
  void tu(String id, String typ, [Map<String, Object?> d = const {}]) => r.nachricht(id, {'typ': typ, ...d});
  Map<String, Object?> privat(String id) => ((r.zustandFuer(id)['privat']! as Map)['zettel']! as Map).cast();
  Map<String, Object?> oeffentlich() => (r.zustandFuer('p1')['zettel']! as Map).cast();

  setUp(() {
    r = _raum();
    figur = kanon.kernverdaechtige.first;
    ort = kanon.graph.raeume.keys.first;
    for (var i = 0; i < 5; i++) {
      r.beitreten('p$i', 'Person $i');
      tu('p$i', 'bereit', {'wert': true});
    }
    tu('p0', 'start', {'rollen': 4});
    expect(() => tu('p1', 'zettel', {'an': 'p2', 'satz': 'ja'}), _fehler('invalid_phase'));
    for (var i = 1; i < 5; i++) {
      tu('p$i', 'rollenGelesen');
    }
    tu('p0', 'weiter');
  });

  test('Ein Zettel kommt nur bei seinem Empfänger an, ohne Unterschrift ohne Absender', () {
    tu('p1', 'zettel', {'an': 'p2', 'satz': 'traueNicht', 'figur': figur});
    tu('p1', 'zettel', {'an': 'p0', 'satz': 'treffen', 'ort': ort, 'unterschrieben': true});
    expect(privat('p2')['post'], [
      {'nr': 1, 'satz': 'traueNicht', 'figur': figur, 'runde': 0, 'gelesen': false},
    ]);
    expect((privat('p0')['post']! as List).single, containsPair('von', 'p1'));
    expect(privat('p1')['frei'], 1);
    tu('p2', 'zettelGelesen', {'nr': 1});
    expect((privat('p1')['gesendet']! as List).first, containsPair('gelesen', true));
    expect(oeffentlich(), {'zahl': 2});
    expect(jsonEncode(r.zustandFuer('p3')), isNot(contains('traueNicht')));
    expect(() => tu('p3', 'zettelGelesen', {'nr': 1}), _fehler('invalid'), reason: 'fremde Post');
  });

  test('Falsche Angaben, Übermaß und Hast weist der Raum ab', () {
    for (final d in <Map<String, Object?>>[
      {'an': 'p1', 'satz': 'ja'},
      {'an': 'niemand', 'satz': 'ja'},
      {'an': 'p2', 'satz': 'Freier Text'},
      {'an': 'p2', 'satz': 'ja', 'figur': figur},
      {'an': 'p2', 'satz': 'traueNicht'},
      {'an': 'p2', 'satz': 'treffen', 'ort': 'mond'},
    ]) {
      expect(() => tu('p1', 'zettel', d), _fehler('invalid'), reason: '$d');
    }
    for (var i = 0; i < ZettelModul.jeRunde; i++) {
      tu('p1', 'zettel', {'an': 'p2', 'satz': 'danke'});
    }
    expect(() => tu('p1', 'zettel', {'an': 'p2', 'satz': 'danke'}), _fehler('zettel_leer'));
    tu('p1', 'ruf', {'art': 'oh', abendZeitFeld: 1000});
    expect(() => tu('p1', 'ruf', {'art': 'oh', abendZeitFeld: 3000}), _fehler('zu_schnell'));
    tu('p2', 'ruf', {'art': 'bravo', abendZeitFeld: 3000});
    expect(oeffentlich()['rufe'], [
      {'nr': 1, 'von': 'p1', 'art': 'oh'},
      {'nr': 2, 'von': 'p2', 'art': 'bravo'},
    ]);
  });

  test('Nach einem Neustart des Gastgebers liegt dieselbe Post da', () {
    tu('p1', 'zettel', {'an': 'p2', 'satz': 'warDort', 'figur': figur, 'ort': ort});
    tu('p3', 'ruf', {'art': 'ruhe', abendZeitFeld: 5});
    final kopie = ProtokollRaum.wiederherstellen(
      [for (final e in jsonDecode(jsonEncode(r.protokoll)) as List) (e as List).cast<Object?>()],
      () => _raum().innen,
    );
    for (final id in r.spielerIds) {
      expect(jsonEncode(kopie.zustandFuer(id)), jsonEncode(r.zustandFuer(id)));
    }
  });
}
