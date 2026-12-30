/// Welches Geräusch hinter welchem Augenblick steckt. Links steht, was passiert, rechts ein Name aus `geraeuschNamen`.
/// Alles, was hier nicht steht, ruft die Aufgabe gleich beim richtigen Namen.
const butlerKlaenge = <String, String>{
  'brett_klingel': 'tuer_glocke',
  'brett_gong': 'turmglocke',
  'brett_schneller': 'bunt_wirbel',
  'befehl': 'regung_stoff',
  'gelungen': 'erfolg',
  'daneben': 'pech',
  'klirren': 'scheppern',
  'poltern': 'scheppern',
  'einschenken': 'hand_platsch',
  'ruehren': 'ding_tasse',
  'wind': 'ding_fenster',
  'teppich': 'tisch_handschuh',
  'klingel': 'tuer_glocke',
  'gong': 'turmglocke',
  'kette': 'tisch_kette',
};

String butlerklang(String name) => butlerKlaenge[name] ?? name;
