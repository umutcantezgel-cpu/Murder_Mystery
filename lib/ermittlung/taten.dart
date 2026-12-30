/// Was die Leute eines Kapitels gerade tun: Steht im Text, dass Sol die Theke wischt, wischt sie sie auch.
///
/// Jeder Eintrag gehört zu einer Begrüßung (Kapitel, dann die Kennung des Gesprächs, `person` oder `person#2`)
/// und gilt, solange genau dieses Gespräch das nächste mit der Person ist. Mit `person@merkmal` gilt er, seit etwas
/// geschehen ist, auch mitten in der Szene. Wer hier fehlt, vertreibt sich die Zeit
/// wie alle anderen.
library;

import 'stand.dart';

class Tat {
  const Tat({this.tut, this.traegt, this.sitzt, this.kniet = false, this.blick});

  /// Name einer `Taetigkeit` der Figuren.
  final String? tut;

  /// Name einer `Last`: was die Person in der Hand hält.
  final String? traegt;

  /// Name einer `Sitzgelegenheit`. Steht sie auf einem Stuhl oder Sofa der Karte, sitzt sie dort.
  final String? sitzt;
  final bool kniet;

  /// Wohin die Knie zeigen (Bogenmaß in Kacheln), wenn es nicht von selbst passt.
  final double? blick;
}

/// Schläft die Person auch dann weiter, wenn man sie anspricht? Ja, solange sie in ihrer Begrüßung selbst kein Wort sagt:
/// Dann beugt man sich über sie, und mehr als ein Murmeln kommt nicht.
bool schlaeftFest(ErmittlungsStand stand, String person) {
  final g = stand.gespraechMit(person);
  return g != null && taten[stand.kapitel.id]?[g.id]?.tut == 'schlafen' && g.gruss.every((z) => z.wer != person);
}

const taten = <String, Map<String, Tat>>{
  'abendfrieden_02': {
    'gisela': Tat(tut: 'stricken'),
    'swantje': Tat(sitzt: 'hocker'),
    'jutta#2': Tat(sitzt: 'hocker'),
  },
  // Er hält die Füße ins Wasser.
  'abendfrieden_04': {'ruediger': Tat(sitzt: 'boden', blick: 0)},
  'abendfrieden_06': {
    'swantje': Tat(tut: 'schlafen'),
    'gisela': Tat(tut: 'schlafen', sitzt: 'hocker'),
    'ruediger': Tat(tut: 'schlafen'),
    'jutta': Tat(sitzt: 'kiste'),
    // Drei Bahnen, Zug um Zug. Danach steht sie mit geschlossenen Augen im Wasser.
    'jutta@ereignis:e_bahnen': Tat(tut: 'schwimmen'),
    'jutta@wahl:e_bahnen=lassen': Tat(tut: 'keine'),
    'jutta@wahl:e_bahnen=rufen': Tat(tut: 'keine'),
  },
  'abendfrieden_07': {
    'jutta#2': Tat(sitzt: 'hocker'),
  },
  'abendfrieden_08': {
    'hilde': Tat(tut: 'stricken'),
    'swantje': Tat(sitzt: 'hocker'),
  },
  'blue_palm_01': {
    'badegast': Tat(tut: 'zeitung'),
    'sol': Tat(tut: 'einschenken'),
    'toby': Tat(sitzt: 'hocker'),
  },
  'blue_palm_02': {
    'viv': Tat(tut: 'tasse'),
    'sol': Tat(tut: 'wischen'),
  },
  'blue_palm_03': {
    'dale': Tat(traegt: 'koffer'),
    'viv': Tat(sitzt: 'hocker'),
  },
  'blue_palm_04': {
    'frank#2': Tat(tut: 'tasse'),
    'viv': Tat(sitzt: 'boden'),
  },
  'blue_palm_05': {
    'dale#3': Tat(sitzt: 'hocker'),
    'frank': Tat(sitzt: 'hocker'),
    'viv': Tat(sitzt: 'boden'),
  },
  'blue_palm_07': {
    'frank': Tat(tut: 'tasse'),
    'sol': Tat(tut: 'putzen'),
    'gus': Tat(tut: 'putzen', sitzt: 'boden'),
    'frank#4': Tat(sitzt: 'hocker'),
    'viv': Tat(sitzt: 'boden'),
  },
  'blue_palm_08': {
    'sol': Tat(tut: 'putzen'),
    'sol#2': Tat(tut: 'wischen'),
    'gus': Tat(tut: 'putzen', sitzt: 'boden'),
    'dale#2': Tat(tut: 'lesen'),
    'marcy#2': Tat(sitzt: 'boden'),
    'frank': Tat(sitzt: 'hocker'),
  },
  'blue_palm_09': {
    'frank#2': Tat(tut: 'lesen'),
    'toby': Tat(tut: 'winken'),
    'sol': Tat(tut: 'einschenken'),
    'toby#2': Tat(tut: 'notiz'),
    'dale#2': Tat(tut: 'telefon'),
    'toby#3': Tat(tut: 'winken'),
    'marcy': Tat(sitzt: 'boden'),
    'frank#3': Tat(sitzt: 'hocker'),
  },
  'geschichte_01': {
    'walter': Tat(tut: 'tasse'),
  },
  'geschichte_02': {
    'nachtradio': Tat(traegt: 'schirmzu'),
  },
  'geschichte_04': {
    'nachtradio': Tat(traegt: 'schirmzu'),
  },
  'geschichte_05': {
    'merle': Tat(traegt: 'taschenlampe'),
  },
  'geschichte_06': {
    'achleitner': Tat(tut: 'uhr'),
  },
  'geschichte_07': {
    'sacht#2': Tat(tut: 'putzen'),
    'marlies': Tat(sitzt: 'hocker'),
    'walter': Tat(sitzt: 'hocker'),
    'pia#2': Tat(sitzt: 'boden'),
    'marlies#2': Tat(sitzt: 'kissen'),
    'pfannstiel#3': Tat(sitzt: 'hocker'),
  },
  'geschichte_08': {
    'kubin#2': Tat(tut: 'wischen'),
    'marlies#2': Tat(sitzt: 'hocker'),
    'yilmaz': Tat(sitzt: 'hocker'),
    'milo': Tat(sitzt: 'hocker'),
    'milo#2': Tat(sitzt: 'hocker'),
    'petersen#4': Tat(sitzt: 'hocker'),
    'brenner#3': Tat(sitzt: 'hocker'),
  },
  'geschichte_09': {
    'marlies#2': Tat(tut: 'notiz'),
    'wenk#2': Tat(tut: 'putzen'),
    'hedda': Tat(tut: 'tasse'),
    'marlies#3': Tat(tut: 'tasse'),
    'wachsmuth': Tat(sitzt: 'hocker'),
    'marlies': Tat(sitzt: 'hocker'),
    'habicht': Tat(sitzt: 'hocker'),
    'nothnagel': Tat(sitzt: 'hocker'),
  },
  'geschichte_10': {
    'burgwart': Tat(traegt: 'laterne'),
    'habicht': Tat(tut: 'verschraenkt', sitzt: 'hocker'),
    'sommerfeld': Tat(tut: 'tasse'),
    'can': Tat(kniet: true),
    'merle#2': Tat(tut: 'lesen', sitzt: 'hocker'),
    'enzo#2': Tat(tut: 'putzen'),
    'merle#3': Tat(tut: 'notiz'),
    'milo#2': Tat(sitzt: 'hocker'),
    'rosi#2': Tat(sitzt: 'hocker'),
    'fatma#2': Tat(sitzt: 'boden'),
    'burgwart#2': Tat(sitzt: 'kiste'),
    'swantje#2': Tat(sitzt: 'hocker'),
    'hedda#2': Tat(sitzt: 'hocker'),
  },
  'geschichte_11': {
    'milo': Tat(tut: 'notiz', sitzt: 'hocker'),
    'milo#2': Tat(tut: 'notiz'),
    'milo#4': Tat(tut: 'telefon'),
    'hedda': Tat(sitzt: 'hocker'),
    'milo#3': Tat(sitzt: 'hocker'),
    'enzo': Tat(sitzt: 'hocker'),
  },
  'geschichte_12': {
    'merle': Tat(kniet: true),
    'swantje': Tat(tut: 'notiz'),
    'nothnagel': Tat(tut: 'notiz'),
    'hedda': Tat(tut: 'lauschen', sitzt: 'hocker'),
    'walter#2': Tat(tut: 'lesen'),
    'burgwart#2': Tat(tut: 'winken'),
    'rojda#2': Tat(tut: 'lauschen'),
    'hedda#2': Tat(tut: 'lauschen', sitzt: 'hocker'),
    'walter': Tat(sitzt: 'hocker'),
    'merle#3': Tat(sitzt: 'hocker'),
  },
  'geschichte_13': {
    'petersen': Tat(traegt: 'umschlag'),
    'marlies#4': Tat(tut: 'tasse'),
    'petersen#2': Tat(sitzt: 'hocker'),
    'fatma': Tat(sitzt: 'hocker'),
    'petersen#3': Tat(sitzt: 'hocker'),
    'milo#2': Tat(sitzt: 'hocker'),
    'kubin#2': Tat(sitzt: 'hocker'),
    'kubin#4': Tat(sitzt: 'hocker'),
    'walter#4': Tat(sitzt: 'hocker'),
  },
  'geschichte_14': {
    'eule': Tat(tut: 'notiz'),
    'krall#2': Tat(tut: 'fegen'),
    'kubin': Tat(traegt: 'aktentasche', sitzt: 'hocker'),
    'marlies': Tat(sitzt: 'hocker'),
    'mond#2': Tat(sitzt: 'hocker'),
    'enzo#2': Tat(sitzt: 'hocker'),
    'marlies#2': Tat(sitzt: 'hocker'),
  },
  'geschichte_15': {
    'walter': Tat(traegt: 'umschlag'),
    'noack': Tat(tut: 'notiz'),
    'rieke': Tat(sitzt: 'hocker'),
    'konstantin': Tat(sitzt: 'hocker'),
    'rieke#4': Tat(sitzt: 'boden'),
    'zumbusch': Tat(sitzt: 'hocker'),
  },
  'geschichte_16': {
    'tjark': Tat(kniet: true),
    'ohlsen': Tat(traegt: 'buecher'),
    'rahimi': Tat(tut: 'einschenken'),
    'ohlsen#2': Tat(tut: 'lesen'),
    'marlies#3': Tat(tut: 'lesen'),
    'marlies': Tat(sitzt: 'hocker'),
    'zoellner': Tat(sitzt: 'hocker'),
    'arne#4': Tat(sitzt: 'hocker'),
  },
  'geschichte_17': {
    'hilde': Tat(tut: 'stricken', sitzt: 'hocker'),
    'tarek': Tat(tut: 'lauschen'),
    'swantje#2': Tat(tut: 'notiz'),
    'milo#6': Tat(kniet: true),
    'gisela': Tat(sitzt: 'hocker'),
    'tarek#2': Tat(sitzt: 'boden'),
    'ruediger#2': Tat(sitzt: 'boden'),
    'ottilie': Tat(sitzt: 'hocker'),
  },
  'geschichte_18': {
    'kamil': Tat(tut: 'putzen'),
    'rojda': Tat(tut: 'lauschen', sitzt: 'hocker'),
    'thekla': Tat(tut: 'notiz'),
    'stiefel#4': Tat(tut: 'putzen'),
    'moser': Tat(tut: 'notiz'),
    'stiefel#2': Tat(sitzt: 'hocker'),
    'thekla#3': Tat(sitzt: 'hocker'),
    'merle#4': Tat(sitzt: 'boden'),
  },
  'geschichte_19': {
    'ilse': Tat(tut: 'lesen', sitzt: 'hocker'),
    'rui#2': Tat(tut: 'notiz'),
    'goran': Tat(sitzt: 'hocker'),
    'dorle': Tat(sitzt: 'hocker'),
    'rui': Tat(sitzt: 'hocker'),
    'goran#3': Tat(sitzt: 'hocker'),
    'ilse#2': Tat(sitzt: 'hocker'),
  },
  'geschichte_20': {
    'kraut': Tat(tut: 'lesen'),
    'taube': Tat(traegt: 'koffer'),
    'mimi#3': Tat(tut: 'schlafen', sitzt: 'kissen'),
    'lorenz#7': Tat(tut: 'zeitung'),
    'tilda': Tat(sitzt: 'kiste'),
    'boettcher': Tat(sitzt: 'hocker'),
  },
  'geschichte_21': {
    'yildiz': Tat(tut: 'notiz'),
    'prange': Tat(tut: 'tasse'),
    'olejnik#2': Tat(tut: 'wischen'),
    'holger#4': Tat(tut: 'lesen'),
    'jette': Tat(tut: 'winken', sitzt: 'hocker'),
    'jette#3': Tat(tut: 'putzen'),
    'mailin': Tat(sitzt: 'hocker'),
    'holger#5': Tat(sitzt: 'kiste'),
  },
  'geschichte_22': {
    'blank': Tat(tut: 'notiz'),
    'siebenhaar': Tat(tut: 'lesen'),
    'milo': Tat(tut: 'notiz', sitzt: 'boden'),
  },
  'geschichte_23': {
    'wenk': Tat(tut: 'wischen'),
    'milo#2': Tat(tut: 'schlafen'),
    'stolze': Tat(traegt: 'aktentasche'),
    'brenner': Tat(sitzt: 'hocker'),
  },
  'geschichte_24': {
    'ohlsen': Tat(traegt: 'buecher'),
    'kessler': Tat(sitzt: 'hocker'),
    'hein': Tat(sitzt: 'hocker'),
    'tjark': Tat(sitzt: 'hocker'),
    'tjark#2': Tat(sitzt: 'boden'),
    'hein#2': Tat(sitzt: 'hocker'),
    'behn#5': Tat(sitzt: 'boden'),
  },
  'gewoelbe_02': {
    'merle#2': Tat(sitzt: 'boden'),
  },
  'gewoelbe_03': {
    'merle': Tat(tut: 'notiz'),
    'rojda': Tat(sitzt: 'boden'),
  },
  'gewoelbe_06': {
    'burgwart': Tat(tut: 'schlafen'),
    'merle': Tat(tut: 'schlafen'),
    'paulina': Tat(tut: 'schlafen'),
    'tomasz': Tat(tut: 'schlafen'),
    'dino': Tat(tut: 'schlafen'),
    'berfin': Tat(tut: 'notiz'),
    'jonas': Tat(tut: 'schlafen'),
    'derya': Tat(tut: 'schlafen'),
    'diyar': Tat(sitzt: 'boden'),
    'merle#2': Tat(sitzt: 'boden'),
  },
  'gewoelbe_07': {
    'lejla': Tat(tut: 'schlafen'),
    'jonas': Tat(tut: 'schlafen'),
    'kamil': Tat(tut: 'schlafen'),
    'tomasz': Tat(tut: 'schlafen'),
    'dino': Tat(tut: 'schlafen'),
    'amar': Tat(tut: 'schlafen'),
    'zofia': Tat(kniet: true),
    'merle': Tat(sitzt: 'hocker'),
  },
  'gewoelbe_08': {
    'burgwart': Tat(tut: 'schlafen'),
    'dino': Tat(tut: 'lauschen'),
    'berfin': Tat(tut: 'notiz', sitzt: 'boden'),
  },
  'gewoelbe_09': {
    'jonas': Tat(tut: 'notiz'),
  },
  'nachtexpress_01': {
    'conductor#2': Tat(sitzt: 'kiste'),
    'secretary#2': Tat(sitzt: 'hocker'),
  },
  'nachtexpress_02': {
    'doctor': Tat(tut: 'putzen'),
    'countess': Tat(tut: 'tasse', sitzt: 'hocker'),
    'student#2': Tat(tut: 'tasse'),
    'waiter#2': Tat(tut: 'putzen'),
    'singer#2': Tat(sitzt: 'hocker'),
    'secretary#2': Tat(sitzt: 'hocker'),
  },
  'nachtexpress_03': {
    'doctor': Tat(tut: 'lesen'),
    'student': Tat(sitzt: 'hocker'),
  },
  'nachtexpress_04': {
    'conductor#2': Tat(traegt: 'laterne', sitzt: 'kiste'),
    'conductor': Tat(sitzt: 'hocker'),
    'secretary': Tat(sitzt: 'hocker'),
  },
  'nachtexpress_05': {
    'waiter': Tat(tut: 'wischen'),
    'student': Tat(tut: 'lesen'),
    'nagl': Tat(tut: 'tasse'),
    'conductor': Tat(traegt: 'laterne'),
    'secretary': Tat(sitzt: 'hocker'),
    'countess': Tat(sitzt: 'hocker'),
    'countess#2': Tat(sitzt: 'hocker'),
  },
  'nachtexpress_06': {
    'conductor#2': Tat(traegt: 'laterne'),
    'conductor#3': Tat(kniet: true),
    'doctor#2': Tat(tut: 'lesen', sitzt: 'hocker'),
    'secretary': Tat(sitzt: 'hocker'),
    'singer#2': Tat(sitzt: 'hocker'),
  },
  'nachtexpress_07': {
    'singer': Tat(tut: 'schlafen'),
    'conductor#2': Tat(tut: 'lauschen'),
    'secretary#2': Tat(tut: 'notiz'),
    'singer#3': Tat(sitzt: 'hocker'),
  },
  'nachtexpress_08': {
    'waiter': Tat(tut: 'putzen'),
    'doctor': Tat(tut: 'lesen', sitzt: 'koffer'),
    'singer': Tat(tut: 'schlafen'),
    'countess': Tat(sitzt: 'hocker'),
    'conductor': Tat(sitzt: 'kiste'),
    'nagl': Tat(sitzt: 'kiste'),
    'secretary': Tat(sitzt: 'hocker'),
  },
  'nachtexpress_09': {
    'aljoscha': Tat(tut: 'zeitung'),
    'odile': Tat(tut: 'stricken'),
    'odile#2': Tat(tut: 'lauschen'),
    'odile#3': Tat(tut: 'stricken'),
    'conductor': Tat(sitzt: 'hocker'),
    'waiter': Tat(sitzt: 'hocker'),
    'wren': Tat(sitzt: 'hocker'),
  },
  'ravensmoor_01': {
    'edmund': Tat(tut: 'notiz', sitzt: 'hocker'),
  },
  'ravensmoor_02': {
    'zofe': Tat(sitzt: 'boden'),
    'anwalt': Tat(sitzt: 'hocker'),
    'gaertner': Tat(sitzt: 'hocker'),
  },
  'ravensmoor_03': {
    'anwalt': Tat(tut: 'notiz'),
    'neffe': Tat(sitzt: 'boden'),
  },
  'ravensmoor_04': {
    'gaertner': Tat(tut: 'tasse', sitzt: 'hocker'),
    'witwe': Tat(tut: 'schlafen'),
    'anwalt': Tat(sitzt: 'hocker'),
  },
  'ravensmoor_05': {
    'neffe': Tat(sitzt: 'hocker'),
    'anwalt': Tat(sitzt: 'hocker'),
    'zofe': Tat(sitzt: 'boden'),
    'gaertner': Tat(sitzt: 'boden'),
    'witwe': Tat(sitzt: 'hocker'),
    'aerztin': Tat(sitzt: 'kiste'),
  },
  'ravensmoor_06': {
    'anwalt': Tat(sitzt: 'hocker'),
  },
  'ravensmoor_07': {
    'koechin': Tat(tut: 'putzen'),
  },
  'ravensmoor_08': {
    'neffe': Tat(kniet: true),
    'aerztin': Tat(traegt: 'arzttasche'),
    'koechin': Tat(sitzt: 'hocker'),
  },
  'ravensmoor_09': {
    'gaertner': Tat(traegt: 'blumen'),
    'neffe': Tat(traegt: 'korb', sitzt: 'hocker'),
    'zofe': Tat(traegt: 'koffer'),
  },
  'schlosskeller_01': {
    'fatma': Tat(tut: 'notiz'),
  },
  'schlosskeller_02': {
    'schneider': Tat(sitzt: 'kiste'),
    'can': Tat(sitzt: 'hocker'),
    'olli': Tat(sitzt: 'hocker'),
  },
  'schlosskeller_06': {
    'fatma': Tat(sitzt: 'hocker'),
    'can': Tat(sitzt: 'hocker'),
  },
  'schlosskeller_07': {
    'selin': Tat(tut: 'schlafen', traegt: 'laterne'),
    'emine': Tat(sitzt: 'boden'),
    'fatma': Tat(sitzt: 'boden'),
    'schneider': Tat(sitzt: 'kiste'),
  },
  'schlosskeller_08': {
    'can': Tat(sitzt: 'boden'),
  },
  'schlosskeller_09': {
    'schneider': Tat(sitzt: 'hocker'),
  },
  'sendeschluss_01': {
    'vera': Tat(tut: 'notiz'),
    'bruno#2': Tat(tut: 'putzen'),
    'poldi#2': Tat(tut: 'notiz'),
    'voss': Tat(sitzt: 'hocker'),
    'falk': Tat(sitzt: 'hocker'),
    'pfoertner': Tat(sitzt: 'hocker'),
    'marlies#2': Tat(sitzt: 'hocker'),
  },
  'sendeschluss_02': {
    'marlies': Tat(tut: 'tasse', sitzt: 'boden'),
    'voss': Tat(sitzt: 'hocker'),
    'poldi#2': Tat(sitzt: 'kiste'),
    'vera': Tat(sitzt: 'hocker'),
  },
  'sendeschluss_03': {
    'hedda': Tat(tut: 'lauschen'),
    'vera': Tat(sitzt: 'hocker'),
    'marlies': Tat(sitzt: 'hocker'),
    'bruno': Tat(sitzt: 'koffer'),
  },
  'sendeschluss_04': {
    'thea': Tat(sitzt: 'koffer'),
    'bruno': Tat(sitzt: 'koffer'),
    'marlies': Tat(sitzt: 'hocker'),
  },
  'sendeschluss_05': {
    'hedda': Tat(sitzt: 'hocker'),
    'karl': Tat(sitzt: 'hocker'),
  },
  'sendeschluss_06': {
    'enzo': Tat(tut: 'wischen'),
    'bruno': Tat(tut: 'putzen'),
    'vera': Tat(tut: 'notiz'),
    'vera#2': Tat(sitzt: 'hocker'),
  },
  'sendeschluss_07': {
    'vera#3': Tat(tut: 'tasse', sitzt: 'hocker'),
    'poldi#2': Tat(tut: 'notiz'),
    'voss': Tat(sitzt: 'hocker'),
    'voss#2': Tat(sitzt: 'kiste'),
    'vera#5': Tat(sitzt: 'hocker'),
    'karl#2': Tat(sitzt: 'boden'),
  },
  'sendeschluss_08': {
    'thea': Tat(tut: 'stricken', sitzt: 'koffer'),
    'vera': Tat(tut: 'schlafen'),
    'marlies#2': Tat(traegt: 'koffer'),
    'voss': Tat(sitzt: 'hocker'),
    'marlies': Tat(sitzt: 'hocker'),
  },
  'sendeschluss_09': {
    'thea': Tat(traegt: 'paket'),
    'falk': Tat(tut: 'wischen'),
    'hedda': Tat(tut: 'telefon'),
    'voss': Tat(tut: 'notiz'),
    'poldi': Tat(tut: 'lauschen'),
    'vera': Tat(sitzt: 'hocker'),
    'marlies': Tat(sitzt: 'hocker'),
    'marlies#2': Tat(sitzt: 'hocker'),
  },
  'siegel_01': {
    'clara': Tat(tut: 'notiz'),
    'clara#2': Tat(tut: 'notiz'),
    'idris#2': Tat(tut: 'einschenken'),
  },
  'siegel_02': {
    'idris': Tat(traegt: 'paket'),
    'idris#2': Tat(tut: 'einschenken'),
    'pip': Tat(sitzt: 'boden'),
    'yusuf#2': Tat(sitzt: 'hocker'),
  },
  'siegel_03': {
    'nadia': Tat(tut: 'notiz', traegt: 'laterne'),
    'clara': Tat(tut: 'tasse', sitzt: 'hocker'),
    'clara#2': Tat(tut: 'tasse'),
    'idris': Tat(sitzt: 'kiste'),
    'pip': Tat(sitzt: 'hocker'),
  },
  'siegel_04': {
    'clara': Tat(tut: 'notiz'),
  },
  'siegel_06': {
    'clara': Tat(tut: 'notiz'),
    'yusuf#2': Tat(tut: 'notiz'),
  },
  'siegel_07': {
    'clara#2': Tat(sitzt: 'boden'),
  },
  'siegel_08': {
    'adelheid': Tat(sitzt: 'hocker'),
  },
  'siegel_09': {
    'nadia': Tat(sitzt: 'hocker'),
    'dame': Tat(sitzt: 'hocker'),
    'nadia#3': Tat(sitzt: 'hocker'),
  },
  'zartbitter_01': {
    'balduin': Tat(traegt: 'laterne'),
    'valentin': Tat(tut: 'wischen'),
    'rosalie': Tat(tut: 'notiz', sitzt: 'hocker'),
    'eugenie': Tat(tut: 'notiz', sitzt: 'hocker'),
    'florentin': Tat(traegt: 'koffer'),
  },
  'zartbitter_02': {
    'valentin': Tat(tut: 'wischen'),
    'rosalie': Tat(tut: 'lauschen'),
    'kaspar': Tat(tut: 'lauschen'),
    'eugenie': Tat(tut: 'notiz'),
    'philippa': Tat(sitzt: 'hocker'),
    'florentin#2': Tat(tut: 'wischen'),
    'balduin#2': Tat(tut: 'umsehen', traegt: 'laterne'),
    'balduin#3': Tat(tut: 'telefon'),
    'balduin#4': Tat(sitzt: 'hocker'),
    'kaspar#4': Tat(tut: 'greifen'),
    'kaspar#5': Tat(sitzt: 'hocker'),
  },
  'zartbitter_03': {
    'rosalie': Tat(tut: 'notiz', sitzt: 'hocker'),
    'florentin#2': Tat(sitzt: 'koffer'),
    'eugenie': Tat(tut: 'notiz'),
    'finchen': Tat(tut: 'putzen'),
    'philippa': Tat(sitzt: 'hocker'),
    'kaspar': Tat(tut: 'lauschen'),
    'balduin': Tat(tut: 'reden', sitzt: 'hocker'),
  },
  'zartbitter_04': {
    'finchen': Tat(tut: 'putzen'),
    'finchen#3': Tat(sitzt: 'hocker'),
    'florentin': Tat(tut: 'lesen', sitzt: 'koffer'),
    'kaspar': Tat(tut: 'putzen'),
    'balduin': Tat(tut: 'lauschen', sitzt: 'hocker'),
  },
  'zartbitter_05': {
    'philippa': Tat(sitzt: 'hocker'),
    'valentin': Tat(tut: 'wischen'),
    'rosalie': Tat(tut: 'notiz'),
    'florentin': Tat(sitzt: 'hocker'),
    'kaspar': Tat(sitzt: 'hocker'),
    'philippa#5': Tat(sitzt: 'hocker'),
    'kaspar#3': Tat(sitzt: 'hocker'),
  },
  'zartbitter_06': {
    'balduin': Tat(sitzt: 'hocker'),
    'kaspar': Tat(tut: 'putzen', sitzt: 'hocker'),
    'kaspar#2': Tat(tut: 'greifen'),
    'eugenie#2': Tat(tut: 'notiz'),
    'kaspar#5': Tat(kniet: true),
    'balduin#3': Tat(sitzt: 'boden'),
    'valentin': Tat(tut: 'wischen'),
    'kaspar#6': Tat(sitzt: 'hocker'),
    'kaspar#7': Tat(tut: 'fegen'),
    'rosalie': Tat(tut: 'notiz'),
    'florentin': Tat(tut: 'lesen', sitzt: 'hocker'),
  },
  'zartbitter_07': {
    'balduin': Tat(sitzt: 'hocker'),
    'eugenie': Tat(sitzt: 'hocker'),
    'kaspar': Tat(tut: 'fegen'),
    'kaspar#3': Tat(sitzt: 'hocker'),
    'balduin#2': Tat(traegt: 'laterne'),
    'florentin': Tat(sitzt: 'hocker'),
  },
  'zartbitter_08': {
    'kaspar': Tat(tut: 'greifen'),
    'florentin': Tat(tut: 'lesen', sitzt: 'kiste'),
    'finchen': Tat(tut: 'wischen'),
    'valentin': Tat(tut: 'tasse'),
    'valentin#2': Tat(tut: 'wischen'),
    'kaspar#3': Tat(sitzt: 'hocker'),
    'balduin': Tat(sitzt: 'hocker'),
    'balduin#2': Tat(sitzt: 'hocker'),
    'florentin#2': Tat(traegt: 'koffer'),
    'finchen#2': Tat(tut: 'putzen'),
  },
  'zartbitter_09': {
    'balduin': Tat(traegt: 'laterne'),
    'florentin': Tat(sitzt: 'koffer'),
    'valentin': Tat(tut: 'ruetteln'),
    'finchen': Tat(tut: 'wischen'),
    'rosalie': Tat(tut: 'notiz'),
    'eugenie': Tat(tut: 'notiz'),
    'philippa': Tat(sitzt: 'hocker'),
    'schutz_gross': Tat(tut: 'stricken', sitzt: 'hocker'),
    'schutz_gross#2': Tat(tut: 'notiz'),
    'schutz_gross#3': Tat(tut: 'stricken', sitzt: 'hocker'),
    'schutz_klein#3': Tat(tut: 'lauschen'),
    'kaspar#2': Tat(sitzt: 'hocker'),
    'eugenie#2': Tat(traegt: 'buecher'),
  },
};
