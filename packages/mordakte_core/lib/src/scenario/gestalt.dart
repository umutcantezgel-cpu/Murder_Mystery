/// Welche Gestalt ein Möbel in der Spielwelt hat.
///
/// Die Karte kennt nur grobe Arten (`cabinet`, `crate`, `table`), von denen
/// Begehbarkeit und Sichtlinien abhängen. Wie das Ding aussieht, steht in
/// seinem Namen: eine „Telefonzelle" ist ein `cabinet`, soll aber wie eine
/// Telefonzelle aussehen. [gestaltNach] liest das aus Kennung und Namen, damit
/// neue Akten ohne eigenes Feld auskommen. Reine Zeichnung: Nichts davon
/// verrät etwas über den Fall.
library;

/// Höhe der Zeichnung je Gestalt (Oberkante, in Kachelhöhen).
const gestaltHoehen = <String, double>{
  // Motel und Haushalt
  'telefonzelle': 1.72,
  'jukebox': 1.3,
  'sonnenliege': 0.42,
  'muellcontainer': 0.74,
  'aktenschrank': 1.22,
  'tresor': 0.98,
  'waescheregal': 1.3,
  'kassettenregal': 1.3,
  'waschmaschine': 0.76,
  'trockner': 0.76,
  'buegeltisch': 0.5,
  'nachttisch': 0.46,
  'faxtheke': 0.61,
  'vermittlung': 0.95,
  'empfang': 0.61,
  'dinertheke': 0.61,
  'anrufbeantworter': 0.5,
  'klavier_rekorder': 0.8,
  'schemel': 0.36,
  'palme': 2.1,
  'blechtonne': 0.68,
  // Zug
  'sortierpult': 1.0,
  'schrankkoffer': 1.24,
  'ueberseekoffer': 0.52,
  'schreibmaschine': 0.45,
  'klapptisch': 0.45,
  'ofen': 1.0,
  // Herrenhaus
  'sekretaer': 1.2,
  'chemiekasten': 0.45,
  'kartentisch': 0.45,
  'lesetisch': 0.45,
  'sideboard': 0.61,
  'vorratsregal': 1.5,
  'rosen': 0.8,
  'buchs': 0.8,
  'geraetekiste': 0.5,
  'eisschrank': 1.28,
  // Burg
  'punschkessel': 0.86,
  'tortenregal': 1.5,
  'kartoffelkiste': 0.42,
  'tiefkuehltruhe': 0.6,
  'sicherungskasten': 1.3,
  'vitrine': 1.36,
  'waeschekorb': 0.5,
  'brunnen_geleucht': 1.5,
  'getraenkekisten': 0.72,
  // Fernsehstudio
  'kamera': 1.2,
  'pult': 0.62,
  'schneidetisch': 0.5,
  'schminktisch': 1.2,
  'tonband': 1.3,
  'kleiderstange': 1.4,
  'kleiderschrank_offen': 1.7,
  'filmregal': 1.5,
  'perueckenregal': 1.3,
  'pinnwand': 1.3,
  'scheinwerfer': 1.5,
  'uebertragungswagen': 1.3,
  'kabeltrommel': 0.56,
  'puppe': 1.55,
  'gemaelde': 1.2,
  'imbiss': 0.45,
  // Lager und Grabung
  'funkgeraet': 0.5,
  'feldbett': 0.34,
  'krug': 0.62,
  'generator': 0.62,
  'wasserkanister': 0.5,
};

/// Regeln in Reihenfolge: Die erste, die passt, gilt. Der Text ist
/// „kennung name" in Kleinbuchstaben; [_Regel.arten] engt die Art ein, wo ein
/// Wort sonst mehrdeutig wäre.
typedef _Regel = ({String muster, String gestalt, Set<String>? arten});

const _regeln = <_Regel>[
  (muster: 'telefonzelle', gestalt: 'telefonzelle', arten: null),
  (muster: 'jukebox|musikbox', gestalt: 'jukebox', arten: null),
  (muster: 'sonnenliege|liegestuhl', gestalt: 'sonnenliege', arten: null),
  (muster: 'palme', gestalt: 'palme', arten: {'tree', 'plant'}),
  (muster: 'müllcontainer|muellcontainer', gestalt: 'muellcontainer', arten: null),
  (muster: 'mülltonne|blechtonne|ölfass|benzinfass', gestalt: 'blechtonne', arten: {'barrel'}),
  (muster: 'aktenschrank', gestalt: 'aktenschrank', arten: null),
  (muster: 'falschem tresor|ölbild', gestalt: 'gemaelde', arten: null),
  (muster: 'tresor|geldschrank', gestalt: 'tresor', arten: null),
  (muster: 'wäscheschrank', gestalt: 'waescheregal', arten: null),
  (muster: 'kassettenregal', gestalt: 'kassettenregal', arten: null),
  (muster: 'waschmaschine', gestalt: 'waschmaschine', arten: null),
  (muster: 'trockner', gestalt: 'trockner', arten: null),
  (muster: 'bügeltisch|bügelbrett', gestalt: 'buegeltisch', arten: null),
  (muster: 'nachttisch|tischchen', gestalt: 'nachttisch', arten: null),
  (muster: 'fax', gestalt: 'faxtheke', arten: {'counter'}),
  (muster: 'vermittlung', gestalt: 'vermittlung', arten: {'counter'}),
  (muster: 'empfang|rezeption', gestalt: 'empfang', arten: {'counter'}),
  (muster: 'diner', gestalt: 'dinertheke', arten: {'counter'}),
  (muster: 'anrufbeantworter', gestalt: 'anrufbeantworter', arten: {'desk'}),
  (muster: 'rekorder', gestalt: 'klavier_rekorder', arten: {'piano'}),
  (muster: 'hocker', gestalt: 'schemel', arten: {'seat', 'chair'}),
  (muster: '(^| )bank ', gestalt: 'party_bank', arten: {'seat'}),
  // Zug
  (muster: 'sortier', gestalt: 'sortierpult', arten: {'counter'}),
  (muster: 'schrankkoffer', gestalt: 'schrankkoffer', arten: null),
  (muster: 'übersee|kabinenkoffer', gestalt: 'ueberseekoffer', arten: null),
  (muster: 'schreibmaschine', gestalt: 'schreibmaschine', arten: {'table', 'desk'}),
  (muster: 'klapptisch|stammplatz', gestalt: 'klapptisch', arten: {'table'}),
  (muster: 'ofen', gestalt: 'ofen', arten: {'fireplace'}),
  (muster: 'pappe', gestalt: 'party_kamin', arten: {'fireplace'}),
  // Herrenhaus
  (muster: 'sekretär', gestalt: 'sekretaer', arten: null),
  (muster: 'chemie', gestalt: 'chemiekasten', arten: {'table'}),
  (muster: 'kartentisch|spieltisch', gestalt: 'kartentisch', arten: {'table'}),
  (muster: 'lesetisch', gestalt: 'lesetisch', arten: {'table'}),
  (muster: 'garderobe|jackenständer', gestalt: 'party_jackenstaender', arten: {'wardrobe'}),
  (muster: 'anrichte', gestalt: 'sideboard', arten: {'cabinet'}),
  (muster: 'speiseschrank|kellerregal|vorräte|vorrat', gestalt: 'vorratsregal', arten: {'cabinet', 'bookshelf'}),
  (muster: 'torte', gestalt: 'tortenregal', arten: {'bookshelf', 'cabinet'}),
  (muster: 'rosen', gestalt: 'rosen', arten: {'bush'}),
  (muster: 'buchsbaum|hecke', gestalt: 'buchs', arten: {'bush'}),
  (muster: 'geräte|werkzeug', gestalt: 'geraetekiste', arten: {'crate'}),
  (muster: 'eisschrank', gestalt: 'eisschrank', arten: null),
  // Burg
  (muster: 'punsch', gestalt: 'punschkessel', arten: null),
  (muster: 'kartoffel', gestalt: 'kartoffelkiste', arten: null),
  (muster: 'tiefkühltruhe', gestalt: 'tiefkuehltruhe', arten: null),
  (muster: 'sicherungskasten', gestalt: 'sicherungskasten', arten: null),
  (muster: 'vitrine', gestalt: 'vitrine', arten: null),
  (muster: 'wäschekorb', gestalt: 'waeschekorb', arten: null),
  (muster: 'truhe', gestalt: 'party_truhe', arten: {'crate'}),
  (muster: 'brunnen', gestalt: 'brunnen_geleucht', arten: {'lamp'}),
  (muster: 'getränkekiste', gestalt: 'getraenkekisten', arten: null),
  (muster: 'regal rechts', gestalt: 'vorratsregal', arten: {'bookshelf'}),
  // Fernsehstudio
  (muster: 'kamera \\d', gestalt: 'kamera', arten: {'tv'}),
  (muster: 'mischpult|regiepult|lichtpult', gestalt: 'pult', arten: null),
  (muster: 'schneidetisch', gestalt: 'schneidetisch', arten: null),
  (muster: 'schminktisch', gestalt: 'schminktisch', arten: null),
  (muster: 'tonbandmaschine', gestalt: 'tonband', arten: null),
  (muster: 'kleiderstange', gestalt: 'kleiderstange', arten: null),
  (muster: 'schrank mit .*(kleider|mäntel|hemd|uniform|kostüm)', gestalt: 'kleiderschrank_offen', arten: {'wardrobe', 'cabinet'}),
  (muster: 'regal mit (film|kriminalfilm|krimi|tierfilm|wochenschau|konzert)', gestalt: 'filmregal', arten: {'bookshelf', 'cabinet'}),
  (muster: 'tonbänder', gestalt: 'filmregal', arten: {'cabinet', 'bookshelf'}),
  (muster: 'perücken', gestalt: 'perueckenregal', arten: null),
  (muster: 'schwarzes brett|pinnwand', gestalt: 'pinnwand', arten: null),
  (muster: 'scheinwerfer', gestalt: 'scheinwerfer', arten: {'lamp'}),
  (muster: 'übertragungswagen', gestalt: 'uebertragungswagen', arten: {'car'}),
  (muster: 'kabeltrommel', gestalt: 'kabeltrommel', arten: null),
  (muster: 'schaufensterpuppe|schneiderpuppe', gestalt: 'puppe', arten: null),
  (muster: 'schnittchen|imbiss', gestalt: 'imbiss', arten: {'table'}),
  // Lager und Grabung
  (muster: 'funkgerät', gestalt: 'funkgeraet', arten: {'table', 'desk', 'counter', 'crate'}),
  (muster: 'feldbett|pritsche', gestalt: 'feldbett', arten: null),
  (muster: 'amphore|tonkrug|krüge|krug ', gestalt: 'krug', arten: null),
  (muster: 'generator|stromaggregat', gestalt: 'generator', arten: null),
  (muster: 'wasserkanister|wasserfass', gestalt: 'wasserkanister', arten: null),
];

/// Die Gestalt eines Möbels der Art [typ] mit Kennung [id] und Namen [name];
/// `null`, wenn die Art allein genügt.
String? gestaltNach({required String typ, required String id, required String name}) {
  final text = '${id.replaceAll('_', ' ')} $name '.toLowerCase();
  for (final r in _regeln) {
    if (r.arten != null && !r.arten!.contains(typ)) continue;
    if (RegExp(r.muster).hasMatch(text)) return r.gestalt;
  }
  return null;
}
