import 'package:mordakte_core/mordakte_core.dart';

import 'dia_spiel.dart';

/// Was die Personen in den Bildern der Diashow einer Akte tun (`content/welt/<akte>/diashow.json`).
/// Ort, Kamera und Besetzung stehen dort; hier steht nur das Spiel, und nur zu dem, was der Text erzählt.
/// Schlüssel ist der Baustein ohne `intro.` und `lacher.lacher_`. Wer fehlt, bekommt eine Rolle nach der Lage
/// ([SpielDia.rolle]). Der Detektiv steht nie selbst im Bild.
const _rollen = <String, Map<String, Map<String, DiaRolle>>>{
  'schlosskeller': {
    'start': {'tugba': DiaRolle.kommt(['winken', 'lachen'], zu: 'dilara'), 'dilara': DiaRolle.steht(['lachen', 'reden'], zu: 'tugba'), 'emine': DiaRolle.steht(['reden', 'zuhoeren'], zu: 'leyla'), 'leyla': DiaRolle.steht(['zuhoeren', 'lachen'], zu: 'emine')},
    'ruestung': {'selin': DiaRolle.kommt(['hurra', 'umsehen'], tempo: 2.6, zu: DiaRolle.moebel)},
    'verlaufen': {'olli': DiaRolle.kommt(['umsehen', 'reden'], tempo: 1.1, zu: '')},
    'kamin': {'meryem': DiaRolle.steht(['geben', 'bueckt'], zu: DiaRolle.moebel)},
    'auftrag': {'schneider': DiaRolle.kommt(['reden', 'geben'], zu: '')},
  },
  'sendeschluss': {
    'start': {'enzo': DiaRolle.steht(['reden', 'geben'], zu: 'hedda'), 'marlies': DiaRolle.steht(['uhr', 'zuhoeren']), 'poldi': DiaRolle.kommt(['zuhoeren', 'umsehen']), 'hedda': DiaRolle.steht(['zuhoeren', 'reden'], zu: 'enzo')},
    'kies': {'poldi': DiaRolle.steht(['bueckt', 'hurra', 'umsehen'], zu: DiaRolle.moebel)},
    'rotstift': {'voss': DiaRolle.kommt(['umsehen', 'bueckt', 'verschraenkt'], tempo: 2.4, zu: DiaRolle.moebel)},
    'ansage': {'marlies': DiaRolle.kommt(['winken', 'reden'], zu: '')},
  },
  'abendfrieden': {
    'start': {'swantje': DiaRolle.kommt(['winken', 'reden']), 'tarek': DiaRolle.steht(['lachen', 'zuhoeren'], zu: 'swantje'), 'hilde': DiaRolle.steht(['reden', 'geben'], zu: 'walter'), 'walter': DiaRolle.steht(['verschraenkt', 'uhr'], zu: 'hilde')},
    'fingerhut': {'jutta': DiaRolle.steht(['bueckt', 'umsehen', 'notiz'], zu: DiaRolle.moebel)},
    'hecke': {'walter': DiaRolle.kommt(['bueckt', 'verschraenkt', 'umsehen'], zu: DiaRolle.moebel)},
    'minka': {'hilde': DiaRolle.kommt(['hurra', 'reden'], tempo: 2.6, zu: DiaRolle.moebel)},
  },
  'siegel': {
    'start': {'harriet': DiaRolle.steht(['notiz', 'reden'], zu: 'yusuf'), 'yusuf': DiaRolle.steht(['zuhoeren', 'reden'], zu: 'harriet'), 'pip': DiaRolle.kommt(['hurra', 'lachen'], tempo: 2.4, zu: 'nadia'), 'nadia': DiaRolle.steht(['lachen', 'zuhoeren'], zu: 'pip')},
    'schluessel': {'konrad': DiaRolle.steht(['tasse', 'umsehen'], zu: '')},
    'zepter': {'pip': DiaRolle.steht(['bueckt', 'jubel'], zu: '')},
    'hut': {'adelheid': DiaRolle.kommt(['hurra', 'verschraenkt'], tempo: 2.4)},
  },
  'zartbitter': {
    'start': {'florentin': DiaRolle.kommt(['winken', 'reden'], tempo: 2.2, zu: 'balduin'), 'balduin': DiaRolle.steht(['uhr', 'verschraenkt'], zu: 'florentin'), 'finchen': DiaRolle.steht(['hurra', 'lachen'], zu: 'philippa'), 'philippa': DiaRolle.steht(['lachen', 'zuhoeren'], zu: 'finchen')},
    'puder': {'valentin': DiaRolle.steht(['geben', 'bueckt', 'umsehen'], zu: DiaRolle.moebel)},
    'senf': {'finchen': DiaRolle.steht(['geben', 'jubel', 'notiz'], zu: DiaRolle.moebel)},
    'bart': {'florentin': DiaRolle.kommt(['umsehen', 'bueckt'], tempo: 2.2)},
  },
  'maskenball': {
    'start': {'oreste': DiaRolle.kommt(['reden', 'verschraenkt'], tempo: 2.2, zu: 'aurora'), 'aurora': DiaRolle.steht(['hurra', 'lachen'], zu: 'oreste'), 'eusebio': DiaRolle.steht(['verschraenkt', 'uhr'], zu: ''), 'bettina': DiaRolle.kommt(['winken', 'lachen'], tempo: 2.4, zu: 'aurora')},
    'puder': {'bettina': DiaRolle.steht(['geben', 'bueckt', 'umsehen'], zu: DiaRolle.moebel)},
    'ansage': {'eusebio': DiaRolle.steht(['reden', 'verschraenkt'], zu: '')},
    'schnabel': {'oreste': DiaRolle.kommt(['bueckt', 'geben', 'umsehen'], tempo: 1.6)},
  },
};

/// Die Diashow [show] mit Regie: dieselben Bilder, in denen die Personen etwas tun.
Diashow mitRegie(Diashow show) => Diashow.ausBildern(show.akte, trocken: show.trocken, [
      for (final d in show.dias)
        SpielDia(
          baustein: d.baustein,
          kamera: d.kamera,
          figuren: d.figuren,
          liegt: d.liegt,
          stimmung: d.stimmung,
          spiel: _rollen[show.akte]?[d.baustein.replaceFirst('intro.', '').replaceFirst('lacher.lacher_', '')] ?? const {},
        ),
    ]);
