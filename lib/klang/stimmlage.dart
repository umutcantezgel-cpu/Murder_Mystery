// Erzeugt mit `werkstatt/stimme.py hoehen <repo>` aus der Besetzung. Nicht von Hand ändern.

/// Mittlere Stimmlage je Akte und Figur in Hertz; `*` gilt überall.
const Map<String, Map<String, int>> stimmlagen = {
  'schlosskeller': {'ahmet': 74, 'aylin': 201, 'baran': 90, 'can': 134, 'dilara': 180, 'emine': 207, 'enes': 123, 'fatma': 161, 'hakan': 99, 'johanna': 188, 'kaan': 83, 'leyla': 219, 'meryem': 204, 'murat': 118, 'olli': 85, 'selin': 238, 'serkan': 99, 'tim': 128, 'tugba': 211, 'zeynep': 175},
  'gewoelbe': {'adnan': 116, 'amar': 104, 'annika': 180, 'azad': 125, 'berfin': 238, 'derya': 219, 'dino': 103, 'diyar': 93, 'elif': 211, 'emre': 130, 'henrik': 83, 'jonas': 111, 'kamil': 99, 'lejla': 204, 'merle': 201, 'moser': 64, 'paulina': 188, 'rojda': 175, 'selin': 207, 'tomasz': 74, 'zofia': 171},
  'ravensmoor': {'aerztin': 188, 'anwalt': 93, 'butler': 74, 'edmund': 118, 'gaertner': 99, 'koechin': 152, 'konstabler': 136, 'neffe': 116, 'witwe': 175, 'zofe': 238},
  'nachtexpress': {'aljoscha': 83, 'conductor': 74, 'countess': 165, 'doctor': 190, 'gendarm': 88, 'lindqvist': 91, 'miss_wren': 200, 'nagl': 104, 'odile': 156, 'secretary': 188, 'singer': 219, 'staatsanwalt': 78, 'student': 126, 'waiter': 85, 'watchmaker': 111, 'wren': 200},
  'blue_palm': {'badegast': 169, 'consuelo': 175, 'dale': 93, 'dottie': 177, 'frank': 74, 'gus': 105, 'hedda': 184, 'kind_band': 272, 'lucky': 95, 'mama_whitmore': 158, 'marcy': 180, 'marlies': 182, 'ruth_band': 219, 'sol': 207, 'toby': 130, 'viv': 152},
  'sendeschluss': {'baeckerin': 201, 'brieftraeger': 102, 'bruno': 111, 'chef': 64, 'enzo': 126, 'falk': 163, 'fernamt': 225, 'greta': 163, 'hedda': 201, 'karl': 102, 'kasselerin': 176, 'marlies': 204, 'oschmann': 151, 'pfoertner': 98, 'poldi': 83, 'quast': 99, 'thea': 165, 'vera': 188, 'voss': 74, 'zeitung': 103},
  'abendfrieden': {'adeyemi': 180, 'baumpflege': 78, 'bruno': 83, 'chefin': 158, 'gisela': 160, 'halm': 100, 'hannes': 93, 'hilde': 190, 'jutta': 152, 'ruediger': 74, 'swantje': 207, 'tarek': 126, 'walter': 96},
  'siegel': {'adelheid': 160, 'clara': 201, 'harriet': 188, 'hassan': 91, 'idris': 74, 'konrad': 93, 'miss_wren': 212, 'morgenroth': 103, 'nadia': 175, 'pip': 130, 'yusuf': 118},
  'post': {'yilmaz': 185},
  'post_gleis_drei': {'loos': 78},
  'post_funken': {'kapitaen': 100, 'wetterfrau': 180},
  '*': {'burgwart': 80, 'can': 134, 'clara': 201, 'crane': 93, 'ebert': 167, 'enzo': 106, 'fatma': 161, 'frank': 68, 'greta': 188, 'hedda': 169, 'jutta': 190, 'kubin': 72, 'marcy': 170, 'marlies': 172, 'merle': 201, 'milo': 239, 'nachtradio': 170, 'petersen': 109, 'rojda': 175, 'ruby': 219, 'schneider': 93, 'sommerfeld': 177, 'swantje': 219, 'tamme': 96, 'walter': 96},
  'geschichte_02': {'burgwart': 80, 'nachtradio': 170},
  'ravensmoor_07': {},
  'ravensmoor_09': {'bodkin': 80, 'nib': 107},
  'geschichte_04': {'fahrer': 104, 'hedda': 184, 'nachtradio': 170},
  'geschichte_05': {'fahrer': 104, 'nachtradio': 170, 'nachtweih': 105},
  'geschichte_06': {'achleitner': 195, 'fahrer': 104, 'moser': 64, 'nachtradio': 170, 'zirngibl': 121},
  'abendfrieden_02': {'chefin': 158},
  'abendfrieden_07': {},
  'abendfrieden_08': {'jutta': 152},
  'siegel_06': {},
  'siegel_07': {},
  'siegel_09': {'colette': 193, 'dame': 212, 'hosni': 184},
  'nachtexpress_01': {'lindqvist': 91, 'miss_wren': 200},
  'nachtexpress_05': {},
  'nachtexpress_06': {},
  'nachtexpress_07': {},
  'nachtexpress_08': {},
  'nachtexpress_09': {},
  'sendeschluss_03': {},
  'sendeschluss_04': {},
  'sendeschluss_06': {},
  'sendeschluss_07': {},
  'sendeschluss_09': {},
};

/// Wie hoch [wer] im Kapitel [kapitel] (`ravensmoor_03`) spricht, oder `null`.
int? stimmlage(String kapitel, String? wer) => stimmlagen[kapitel]?[wer] ?? stimmlagen[kapitel.split('_').take(kapitel.split('_').length - 1).join('_')]?[wer] ?? stimmlagen['*']?[wer];
