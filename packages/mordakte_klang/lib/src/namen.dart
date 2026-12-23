/// Geräusche der App: Name und Zahl der Fassungen. Die Dateien heißen
/// `assets/klang/<name>.ogg`, bei mehreren Fassungen `<name>1.ogg`,
/// `<name>2.ogg` … Beim Abspielen wechselt die App zwischen den Fassungen,
/// damit Wiederholungen nicht mechanisch klingen.
const Map<String, int> geraeuschNamen = {
  // Bedienung
  'knopf': 3,
  'blatt': 4,
  'karte': 3,
  'stempel': 3,
  'tippen': 6,
  'glocke': 1,
  'siegel': 2,
  'feder': 3,
  // Welt
  'schritt_stein': 5,
  'schritt_kies': 5,
  'schritt_schnee': 5,
  'schritt_holz': 5,
  'schritt_sand': 5,
  'tuer': 3,
  'klopfen': 2,
  'donner': 3,
  'wuerfel': 4,
  'streichholz': 1,
  'telefon': 1,
  'foto': 1,
  'dia': 3,
  'nadel': 2,
  'turmglocke': 1,
  'ticken': 2,
  'wecker': 1,
  // Würfelproben (musikalisch, in D)
  'erfolg': 1,
  'pech': 1,
};

/// Dateinamen (ohne Endung) aller Fassungen von [name].
List<String> geraeuschDateien(String name) {
  final n = geraeuschNamen[name] ?? 0;
  return n == 1 ? [name] : [for (var i = 1; i <= n; i++) '$name$i'];
}

/// Akten mit eigener Musik: `musik_<akte>.ogg`, dazu die Spannungsspur
/// `musik_<akte>_spannung.ogg`, auf die Probe gleich lang, und eine ruhige
/// Fassung für die Gespräche, `musik_<akte>_ruhig.ogg`.
const Set<String> musikMitSpannung = {'schlosskeller', 'gewoelbe', 'ravensmoor', 'nachtexpress', 'blue_palm', 'sendeschluss', 'abendfrieden', 'siegel'};
