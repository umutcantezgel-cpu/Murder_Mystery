/// Beispielszenen für Tests und Bildwerkstatt, zugleich Vorlage für das Format.
library;

/// Ein Arbeitszimmer: Papiere wegschieben, UV-Licht, Lupe.
const schreibtischSzene = <String, Object?>{
  'handgriff': 'nahaufnahme',
  'titel': 'Der Schreibtisch',
  'auftrag': 'Jemand hat hier gesucht. Finde, was er übersehen hat.',
  'grund': 'schreibtisch',
  'funde': [
    {'id': 'halbes_blatt', 'was': 'halbblatt', 'x': 34, 'y': 40, 'gross': 1.3, 'name': 'Ein halbes Blatt', 'text': 'Unten ist es sauber abgeschnitten. Wer schneidet einen Brief entzwei?'},
    {'id': 'haar', 'was': 'haar', 'x': 74, 'y': 22, 'gross': 0.5, 'sicht': 'lupe', 'name': 'Ein rotblondes Haar', 'text': 'Es klebt am Rand der Lederauflage.'},
    {'id': 'fingerabdruck', 'was': 'fingerabdruck', 'x': 72, 'y': 74, 'gross': 1.5, 'sicht': 'uv', 'name': 'Ein abgewischter Abdruck', 'text': 'Hier hat jemand gründlich geputzt. Nicht gründlich genug.'},
    {'id': 'siegel', 'was': 'siegel', 'x': 24, 'y': 80, 'noetig': false, 'name': 'Ein Stück Siegellack', 'text': 'Noch weich an der Unterseite.'},
  ],
  'dinge': [
    {'was': 'papiere', 'lose': true, 'ueber': 'halbes_blatt', 'dreh': 8, 'gross': 1.15},
    {'was': 'taschentuch', 'lose': true, 'ueber': 'siegel', 'gross': 0.9},
    {'was': 'tintenfass', 'x': 86, 'y': 8, 'text': 'Die Tinte ist noch feucht.'},
    {'was': 'fuellfeder', 'x': 58, 'y': 7, 'dreh': -14},
    {'was': 'buch', 'x': 84, 'y': 48, 'dreh': 5, 'text': 'Ein Kassenbuch. Die letzten Seiten sind leer.'},
    {'was': 'brille', 'x': 44, 'y': 64, 'dreh': 12, 'text': 'Eine Lesebrille.'},
    {'was': 'tassenrand', 'x': 55, 'y': 88},
  ],
};

/// Nachts im Garten: nur die Lampe, Abdrücke im Streiflicht.
const gartenSzene = <String, Object?>{
  'handgriff': 'nahaufnahme',
  'titel': 'Das Beet unter dem Fenster',
  'auftrag': 'Es ist stockdunkel. Leuchte flach über den Boden.',
  'grund': 'erde',
  'licht': 'dunkel',
  'funde': [
    {'id': 'schuh', 'was': 'schuhabdruck', 'x': 66, 'y': 34, 'gross': 1.6, 'dreh': 18, 'sicht': 'lampe', 'name': 'Ein Schuhabdruck', 'text': 'Tief eingedrückt. Hier stand jemand lange still.'},
    {'id': 'knopf', 'was': 'knopf', 'x': 30, 'y': 66, 'gross': 1.4, 'name': 'Ein Hornknopf', 'text': 'Ein Faden hängt noch daran.'},
    {'id': 'fetzen', 'was': 'stofffetzen', 'x': 78, 'y': 78, 'gross': 1.3, 'name': 'Ein Fetzen Stoff', 'text': 'Am Rosendorn hängen geblieben.'},
  ],
  'dinge': [
    {'was': 'laub', 'lose': true, 'ueber': 'knopf'},
    {'was': 'laub', 'lose': true, 'x': 76, 'y': 58, 'gross': 0.9},
    {'was': 'zweig', 'x': 40, 'y': 20, 'gross': 1.3},
  ],
  'streu': ['blatt', 'ahornblatt', 'kiesel', 'zweig'],
  'menge': 14,
};

/// Eine Grabung: Sand wegpinseln.
const grabungSzene = <String, Object?>{
  'handgriff': 'nahaufnahme',
  'titel': 'Planquadrat sieben',
  'auftrag': 'Pinsle vorsichtig frei, was der Sand verdeckt.',
  'grund': 'erde',
  'rahmen': 'grube',
  'belag': 'sand',
  'funde': [
    {'id': 'papyrus', 'was': 'papyrus', 'x': 34, 'y': 34, 'gross': 1.5, 'sicht': 'pinsel', 'name': 'Ein Stück Papyrus', 'text': 'Ein Zeichen ist rot.'},
    {'id': 'skarabaeus', 'was': 'skarabaeus', 'x': 70, 'y': 60, 'gross': 1.4, 'sicht': 'pinsel', 'name': 'Ein Skarabäus', 'text': 'Auf der Unterseite fehlt der Staub. Er liegt erst seit gestern hier.'},
    {'id': 'scherbe', 'was': 'tonscherbe', 'x': 30, 'y': 74, 'gross': 1.4, 'sicht': 'pinsel', 'name': 'Eine Scherbe', 'text': 'Sie passt zum Krug im Zelt.'},
  ],
};
