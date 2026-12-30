import 'dart:math' as math;

import 'package:flutter/foundation.dart' show mapEquals;
import 'package:mordakte_core/mordakte_core.dart' show PropDef, TileGrid;

import 'klang.dart';

/// Wo eine Klangquelle für das Ohr der eigenen Figur steht: [laut] 0..1,
/// [lage] von −1 (links) bis 1 (rechts).
typedef Ortsklang = ({double laut, double lage});

/// Klänge mit Ort: Der Kamin knistert, die Standuhr tickt, das Neonschild
/// summt, lauter je näher die eigene Figur steht und gedämpft durch Wände. Im
/// Haus tritt zugleich zurück, was draußen rauscht.
///
/// Die Karte ruft nur [hoere]; verschwindet sie, endet alles mit ihrer
/// Atmosphäre ([Klang.atmosphaereSpielen] mit `null`).
class Klangquellen {
  Klangquellen._();
  static final Klangquellen instanz = Klangquellen._();

  /// Art des Gegenstands → Schleife (Datei: `musikDatei`).
  static const dinge = {
    'fireplace': 'quelle_kamin',
    'clock': 'quelle_standuhr',
    'tv': 'quelle_fernseher',
    'neon_sign': 'quelle_neon',
    'fridge': 'quelle_kuehlung',
    'vending': 'quelle_kuehlung',
    'stove': 'quelle_herd',
    'party_herd': 'quelle_herd',
    'party_teekocher': 'quelle_herd',
    'sink': 'quelle_hahn',
    'party_brunnen': 'quelle_brunnen',
  };

  /// Gestalt des Gegenstands → Schleife. Sie geht der Art vor, denn eine Jukebox
  /// ist auf der Karte ein Automat und eine Kamera ein Fernseher. `null` heißt:
  /// Dieses Ding schweigt, auch wenn seine Art sonst klingt. Der Kamin im
  /// Schloss (`party_kamin`) ist kalt, im Ziehbrunnen steht das Wasser still.
  static const gestalten = <String, String?>{
    'jukebox': 'quelle_jukebox',
    'waschmaschine': 'quelle_waschmaschine',
    'trockner': 'quelle_trockner',
    'bienenkasten': 'quelle_bienen',
    'regentonne': 'quelle_regentonne',
    'brunnen_geleucht': 'quelle_brunnen',
    'sicherungskasten': 'quelle_brummen',
    'telefonzelle': 'quelle_neon',
    'uebertragungswagen': 'quelle_brummen',
    'ofen': 'quelle_kamin',
    'kachelofen': 'quelle_kamin',
    'heizkessel': 'quelle_kessel',
    'schoko_kessel': 'quelle_schokokessel',
    'schoko_laufband': 'quelle_laufband',
    'schoko_brunnen': 'quelle_schokobrunnen',
    'schoko_walzwerk': 'quelle_walzwerk',
    'schoko_druck': 'quelle_druckmesser',
    // Hinter der Bretterwand grunzt es.
    'schoko_bretter': 'quelle_trueffel',
    // Venedig: Die Spieluhr hat ausgespielt, der Pfau noch lange nicht.
    'pal_spieluhr': 'quelle_walze',
    'pal_pfau': 'quelle_pfau',
    'pal_gondel_mitte': 'quelle_gondel',
    'pal_wassertor': 'quelle_wassertor',
    // Dieses Tor hat ein Uhrwerk (`<erster Raum>/<Gestalt oder Art>`).
    'kesselhaus/party_tor': 'quelle_torwerk',
    'kamera': null,
    'party_kamin': null,
    'ziehbrunnen': null,
  };

  /// Schleifen, die selbst Musik sind. Wer davorsteht, hört sie statt der
  /// Filmmusik, siehe [Klang.ortsklaenge].
  static const musik = {'quelle_jukebox', 'quelle_grammophon', 'quelle_klavier', 'quelle_klaviertief', 'quelle_klavierdunkel', 'quelle_geige', 'quelle_viertakt', 'quelle_hauskonzert', 'quelle_verstaerker', 'quelle_herren'};

  /// Räume, in denen selbst etwas läuft, auch wenn kein Gegenstand dafür auf
  /// der Karte steht. Es klingt aus ihrer Mitte.
  static const raeume = {
    'generatorzelt': 'quelle_generator',
    'funkzelt': 'quelle_funk',
    // Das Museum am Markt: der Saal der vierzig Uhren, und beim Wächter läuft das Radio.
    'uhren': 'quelle_uhren',
    'wache': 'quelle_nachtradio',
    // Im Haus am Hang gehört der Tagesraum nachts elf Fischen.
    'tagesraum': 'quelle_aquarium',
    // Brückenstraße und Hafen: eine Rinne mit Takt, vier Maschinen, eine Tafel, die es sich anders überlegt.
    'bruecken_strasse': 'quelle_dachrinne',
    'waschsalon': 'quelle_waschmaschine',
    'wartehalle': 'quelle_klapptafel',
    'fischbude': 'quelle_bratpfanne',
    'barkasse': 'quelle_barkasse',
    // Der Bach kommt unter der Burg hervor und läuft durch den Zwinger.
    'zwinger': 'quelle_bach',
    'wasserstollen': 'quelle_bach',
    // Das Freibad: drei Pumpen in einem Ton, ein Trockner für zwei Schwestern, sieben Größen Pommes und ein Pilz, aus dem es regnet.
    'pumpenkeller': 'quelle_pumpen',
    'umkleiden': 'quelle_haartrockner',
    'kiosk': 'quelle_fritteuse',
    'planschbecken': 'quelle_wasserpilz',
    // Auf dem See: Herr Müller unter Deck, fünf Herren am Bug, ein Schwan zum Treten und ein Kocher für zwanzig Eier.
    'schiff_maschine': 'quelle_mueller',
    'schiff_vordeck': 'quelle_herren',
    'tretschwan': 'quelle_schwan',
    'pensionskueche': 'quelle_eierkocher',
    // Die Schule am Lindenwall: Fritzi spielt gegen sich selbst, fünf Kugeln, ein übermüdeter Kopierer, ein Gulasch, ein Leimtopf.
    'schulhof': 'quelle_tischtennis',
    'physiksaal': 'quelle_kugelstoss',
    'lehrerzimmer': 'quelle_kopierer',
    'mensa': 'quelle_gulasch',
    'schulhof/werkstatt': 'quelle_werkstatt',
  };

  /// Was gerade anders läuft als sonst: Gestalt oder Raum → Schleife, `null`
  /// steht still. In den Kapiteln fällt der Motor aus, und jemand legt eine
  /// Platte auf, siehe `kapitelGeraete` in geschichte.dart. `klang/<raum>` gibt
  /// einem Raum eine andere Atmosphäre als in [raumklang].
  Map<String, String?> get geraete => _geraete;
  Map<String, String?> _geraete = const {};
  set geraete(Map<String, String?> neu) {
    if (mapEquals(neu, _geraete)) return;
    _geraete = neu;
    _treu = 0;
    if (_karte case final k?) _orte = orte(k, neu);
  }

  /// Räume, die anders klingen als das Haus um sie herum: Unter der Erde
  /// verstummt das Lager, in der Regie brummen die Röhren. Raum der Karte →
  /// Atmosphäre.
  static const raumklang = {
    'grabkammer': 'atmo_grab',
    'vorkammer': 'atmo_grab',
    'regie': 'atmo_regie',
    'tonkabine': 'atmo_regie',
    'innenhof': 'atmo_wind',
    'gangway': 'atmo_wind',
    'platform': 'atmo_wind',
    'cellar': 'atmo_keller',
    'speisekammer': 'atmo_keller',
    'kamin_gewoelbe': 'atmo_keller',
    'depot': 'atmo_depot',
    'lieferhof': 'atmo_schnee',
    // Der Palazzo Serafin: Hof, Halle, Bootshaus und Steg gehören dem Kanal (`<erster Raum>/<Raum>`).
    'bibliothek/hof': 'atmo_kanal',
    'bibliothek/steg': 'atmo_kanal',
    'bibliothek/wasserhalle': 'atmo_kanal',
    'bibliothek/bootshaus': 'atmo_kanal',
    'fabrikhof': 'atmo_schnee',
    // Paris: der Gang mit dem Glasdach, was dahinter liegt, und gegenüber das Gefängnis.
    'passage': 'atmo_passage',
    'torbogen': 'atmo_passage',
    'cafe': 'atmo_cafe',
    'bureau': 'atmo_depot',
    'schneidezimmer': 'atmo_depot',
    'archiv_paris': 'atmo_depot',
    'pforte_paris': 'atmo_gefaengnis',
    'besuch_paris': 'atmo_gefaengnis',
    'zelle_neun': 'atmo_gefaengnis',
    // Der Bergbahnhof: draußen Schnee, und in der Seilkammer steht das Tor zur Nacht.
    'bahnsteig': 'atmo_schnee',
    'rampe': 'atmo_schnee',
    'seilkammer': 'atmo_schnee',
    // Die Brückenstraße im Tauwetter. Ins Besuchszimmer kommt nur, was draußen tropft.
    'strasse_tau': 'atmo_tauwetter',
    'hinterhof_tau': 'atmo_tauwetter',
    'bureau_falk': 'atmo_depot',
    'schneideraum': 'atmo_depot',
    'detektei_vorn': 'atmo_buero',
    'detektei_buero': 'atmo_buero',
    'pforte_haft': 'atmo_gefaengnis',
    'zelle_haft': 'atmo_gefaengnis',
    'konditorei': 'atmo_cafe',
    // Die freie Altstadt: Zwei Türen stehen offen.
    'buchladen': 'atmo_buchladen',
    // Höfe gibt es viele. Dieser gehört zum Haus der Detektei (`<erster Raum>/<Raum>`).
    'petersen/hof': 'atmo_altstadt_schnee',
    'terrasse': 'atmo_schnee',
    // Die Kammerspiele: Hinter der Bühne ist es leise, unter ihr noch leiser.
    'garderobe/garderobe': 'atmo_leerbuehne',
    'garderobe/fundus': 'atmo_leerbuehne',
    'garderobe/unterbuehne': 'atmo_keller',
    'garderobe/lichtraum': 'atmo_regie',
    'garderobe/markt': 'atmo_altstadt_schnee',
    // Die Tannenhöhe: Zwischen den Briefen und hinter Milchglas ist die Feier weit weg.
    'regie/archiv': 'atmo_depot',
    'regie/heizungskeller': 'atmo_keller',
    'regie/bergstation': 'atmo_mast',
    'regie/terrasse_mast': 'atmo_mast',
    // Die Brückenstraße im März: Drinnen hört man das Tauen durch das Fenster.
    'fahrradwerkstatt': 'atmo_taustube',
    'waschsalon': 'atmo_taustube',
    'flur_fuenf': 'atmo_taustube',
    'stube_fuenf': 'atmo_taustube',
    'treppe_neun': 'atmo_taustube',
    'poststelle': 'atmo_taustube',
    'sortierraum': 'atmo_taustube',
    'zelle_vier': 'atmo_taustube',
    'konditorei_mandel': 'atmo_cafe',
    // Die Landungsbrücken: Auf der Barkasse und in den Kojen redet das Wasser hinter der Wand.
    'barkasse': 'atmo_unterdeck',
    'lotsenstube': 'atmo_unterdeck',
    // Unter der Burg: der Wetterstollen und die Stube der Bergleute.
    'stollen': 'atmo_stollen',
    'kammer': 'atmo_stollen',
    'wasserstollen': 'atmo_stollen',
    'speicherboden': 'atmo_depot',
    'pumpenkeller': 'atmo_keller',
    // Die „Geduld“: Unter Deck redet das Wasser mit dem Blech. In der Pension ticken die Uhr und zwanzig Tassen.
    'schiff_maschine': 'atmo_schiffsbauch',
    'schiff_kajuete': 'atmo_schiffsbauch',
    'schiff_kombuese': 'atmo_schiffsbauch',
    'schiff_salon': 'atmo_schiffsbauch',
    'fruehstueck': 'atmo_pension',
    'pensionskueche': 'atmo_pension',
    'diele': 'atmo_pension',
    'zimmer_vier': 'atmo_pension',
    // Achtundzwanzig Kinder atmen anders als eine leere Turnhalle, und unter dem Blech der Kuppel knackt es.
    'schulhof': 'atmo_schulhof',
    'klasse': 'atmo_klasse',
    'physiksaal': 'atmo_klasse',
    'kartenraum': 'atmo_klasse',
    'turnhalle': 'atmo_turnhalle',
    'sternwarte': 'atmo_sternwarte',
    // Im Oktober hat Saal vier ein Loch in der Decke, so groß wie ein Klavier.
    'saal_vier': 'atmo_saalvier',
    'packraum': 'atmo_depot',
    // Im Haus am Hang kommen hinter einer niedrigen Tür alle vier Rohre zusammen.
    'rohrkeller': 'atmo_rohrgang',
  };

  /// Ab dieser Entfernung (Kacheln) ist nichts mehr zu hören.
  static const reichweite = 7.5;

  /// Schleifen, die man im ganzen Haus hört, und wie weit. Ruby spielt im
  /// dunklen Zug so laut, dass es bis in den Gepäckwagen kommt. Wer in der
  /// Passage steht, hört hinten jemanden tippen und kann dem Geräusch nachgehen.
  /// Auf dem Bergbahnhof summt es durch die Wand, und in der Küche schnattert es.
  /// In der Altstadt findet man Ilja und den Kasper mit den Ohren. Im Theater
  /// klopft es unter der Bühne, und im Foyer tutet ein Hörer, der noch schwingt.
  /// Herrn Habichts einzelne Töne hört man auf der ganzen Station, und wer im
  /// Studio steht, hört nebenan zwei Maschinen. Am Hafen wartet Frieda mit
  /// laufendem Motor, auf dem See hört man fünf Herren, die nicht singen, und auf
  /// dem Schulhof einen Ball.
  static const weit = {'quelle_klavierdunkel': 40.0, 'quelle_tippen': 14.0, 'quelle_seilrad': 18.0, 'quelle_gans': 15.0, 'quelle_geige': 19.0, 'quelle_kasper': 15.0, 'quelle_fegen': 10.0, 'quelle_marktbrunnen': 9.0, 'quelle_hauskonzert': 30.0, 'quelle_viertakt': 11.0, 'quelle_foyer': 15.0, 'quelle_rohrklopfen': 14.0, 'quelle_hoererpendelt': 20.0, 'quelle_einzeltoene': 26.0, 'quelle_rositippt': 16.0, 'quelle_barkasse': 13.0, 'quelle_klapptafel': 12.0, 'quelle_herren': 14.0, 'quelle_mueller': 11.0, 'quelle_tischtennis': 12.0};

  /// Was im Fahrstuhlschacht zusammenkommt, wenn es irgendwo im Haus klingt, und
  /// auf welcher Seite man es hört. Alle Stockwerke auf einmal, siehe [_imSchacht].
  static const imSchacht = {'quelle_bleche': -0.65, 'quelle_viertakt': 0.3, 'quelle_schluesselbein': -0.3, 'quelle_radiokind': 0.65};

  /// Was hinter einer Wand noch ankommt.
  static const hinterWand = 0.28;

  /// Was vom Wetter im Haus noch ankommt.
  static const imHaus = 0.45;

  /// Was sich bewegt oder kommt und geht, etwa wer auf seinem Posten
  /// schnarcht: Schleife und Ort, gefragt bei jeder Rechnung.
  Iterable<(String, double, double)> Function()? lebendes;

  static const _abstand = 0.2;
  double _seit = _abstand;
  TileGrid? _karte;
  List<(String, double, double)> _orte = const [];

  /// Raum, in dem die Figur steht, und seit wie vielen Rechnungen. Wer nur in
  /// der Tür steht, hört noch den alten.
  String? _raum;
  int _treu = 0;

  /// Einmal je Bild mit dem Ort der eigenen Figur; rechnet fünfmal je Sekunde.
  void hoere(TileGrid? karte, double x, double y, double dt) {
    _seit += dt;
    if (karte == null || _seit < _abstand && identical(karte, _karte)) return;
    _seit = 0;
    if (!identical(karte, _karte)) {
      _karte = karte;
      _orte = orte(karte, _geraete);
      _raum = null;
      _treu = 0;
    }
    final raum = karte.roomAtPos(x, y);
    if (raum != null) {
      _treu = raum.id == _raum ? _treu + 1 : 0;
      _raum = raum.id;
      if (_treu == 2) Klang.instanz.raumAtmosphaere(_geraete['klang/$_raum'] ?? raumklang['${karte.map.rooms.first.id}/$_raum'] ?? raumklang[_raum]);
    }
    Klang.instanz.ortsklaenge(anStelle(karte, [..._orte, ...?lebendes?.call()], x, y), draussen: raum?.outdoor ?? true);
  }

  /// Alle klingenden Dinge und Räume von [karte] mit ihrer Mitte.
  static List<(String, double, double)> orte(TileGrid karte, [Map<String, String?> geraete = const {}]) => [
        for (final p in karte.map.props)
          if (_schleife(p, geraete, karte.map.rooms.first.id) case final name?) (name, p.x + 0.5, p.y + 0.5),
        for (final r in karte.map.rooms)
          if (geraete.containsKey(r.id) ? geraete[r.id] : raeume['${karte.map.rooms.first.id}/${r.id}'] ?? raeume[r.id] case final name?) (name, r.x + r.w / 2, r.y + r.h / 2),
      ];

  static String? _schleife(PropDef p, Map<String, String?> geraete, String haus) {
    // Beim Kamin im Schloss steht die Gestalt schon in der Art.
    for (final g in [p.gestalt, p.type]) {
      if (geraete.containsKey(g)) return geraete[g];
      if (gestalten['$haus/$g'] ?? gestalten[g] case final name?) return name;
      if (gestalten.containsKey(g)) return null;
    }
    return dinge[p.type];
  }

  /// Je Schleife die lauteste Quelle an der Stelle ([x], [y]). Gleiche Dinge
  /// klingen nie doppelt, sonst löschten sie sich gegenseitig aus.
  static Map<String, Ortsklang> anStelle(TileGrid karte, List<(String, double, double)> orte, double x, double y) {
    final erg = <String, Ortsklang>{};
    for (final (name, qx, qy) in orte) {
      final dx = qx - x, dy = qy - y, bis = weit[name], weg = math.sqrt(dx * dx + dy * dy) * (bis == null ? 1 : reichweite / bis);
      if (weg >= reichweite) continue;
      // Nah fast gleich laut, danach fällt es wie im Raum ab und endet weich.
      final rest = 1 - weg / reichweite;
      var laut = rest * math.min(1, 2.2 / (0.9 + weg));
      if (!karte.lineOfSight(x, y, qx, qy)) laut *= bis == null ? hinterWand : 0.6;
      if (laut < 0.02 || laut <= (erg[name]?.laut ?? 0)) continue;
      // Rechts auf dem Schirm liegt, was nach x wächst und nach y fällt.
      erg[name] = (laut: laut, lage: ((dx - dy) / 7).clamp(-0.7, 0.7));
    }
    _horcheAmSchacht(erg, karte, orte, x, y);
    return erg;
  }

  /// Wer am Fahrstuhl steht, hört durch den Schacht, was in allen Wohnungen vor sich geht.
  static void _horcheAmSchacht(Map<String, Ortsklang> erg, TileGrid karte, List<(String, double, double)> orte, double x, double y) {
    for (final (name, _, _) in orte) {
      final lage = imSchacht[name];
      if (lage == null) continue;
      for (final p in karte.map.props) {
        if (p.gestalt != 'fahrstuhl') continue;
        final dx = p.x + 0.5 - x, dy = p.y + 0.5 - y, laut = 0.5 * (1 - math.sqrt(dx * dx + dy * dy) / 4.5);
        if (laut > (erg[name]?.laut ?? 0.02) && karte.lineOfSight(x, y, p.x + 0.5, p.y + 0.5)) erg[name] = (laut: laut, lage: lage);
      }
    }
  }
}
