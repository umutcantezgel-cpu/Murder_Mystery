import 'package:mordakte_core/mordakte_core.dart';
import 'package:test/test.dart';

void main() {
  test('Namen führen zur passenden Gestalt', () {
    String? g(String typ, String name) => gestaltNach(typ: typ, id: name.toLowerCase().replaceAll(' ', '_'), name: name);
    expect(g('cabinet', 'Telefonzelle'), 'telefonzelle');
    expect(g('cabinet', 'Ölbild mit falschem Tresor'), 'gemaelde');
    expect(g('cabinet', 'Wandtresor'), 'tresor');
    expect(g('seat', 'Sitzbank'), isNull);
    expect(g('seat', 'Bank am Kamin'), 'party_bank');
    expect(g('tv', 'Kamera 2'), 'kamera');
    expect(g('tv', 'Fernseher'), isNull);
    expect(g('wardrobe', 'Schrank mit Mänteln'), 'kleiderschrank_offen');
    expect(g('fireplace', 'Kamin'), isNull);
    expect(g('crate', 'Bienenkasten'), 'bienenkasten');
    expect(g('party_brunnen', 'Alter Brunnen'), 'ziehbrunnen');
    expect(g('party_brunnen', 'Brunnen'), isNull);
  });

  test('Einrichtung des Bergbahnhofs', () {
    String? g(String typ, String name) => gestaltNach(typ: typ, id: 'ding', name: name);
    expect(g('counter', 'Hebelbank mit acht Hebeln'), 'hebelbank');
    expect(g('crate', 'Rollenbahn'), 'rollenbahn');
    expect(g('table', 'Große Waage'), 'frachtwaage');
    expect(g('luggage', 'Großer Instrumentenkasten'), 'basskasten');
    expect(g('cabinet', 'Seilrad'), 'seilrad');
    expect(g('crate', 'Gondel aus Blech'), 'gondel');
    expect(g('desk', 'Pult mit dem Mikrofon'), 'mikrofonpult');
  });

  test('Das Haus am Heiligabend', () {
    String? g(String typ, String name) => gestaltNach(typ: typ, id: 'ding', name: name);
    expect(g('tree', 'Christbaum'), 'christbaum');
    expect(g('statue', 'Skelett mit einem Schal'), 'skelett');
  });

  test('Einrichtung der Detektei', () {
    String? g(String typ, String name) => gestaltNach(typ: typ, id: 'ding', name: name);
    expect(g('wardrobe', 'Der verschlossene Schrank'), 'siegelschrank');
    expect(g('wardrobe', 'Vales versiegelter Schrank'), 'valeschrank');
    expect(g('statue', 'Büste von Vale'), 'bueste');
    expect(g('statue', 'Büste von Vale mit Schal'), 'bueste_schal');
    expect(g('statue', 'Büste von Vale ohne Nase'), 'bueste_nasenlos');
    expect(g('desk', 'Tisch mit dem Tonbandgerät'), 'tonbandtisch');
    expect(g('cabinet', 'Kommode mit dem Radio'), 'radiokommode');
    expect(g('party_truhe', 'Alte Seekiste'), 'seekiste');
    expect(g('stove', 'Kachelofen'), 'kachelofen');
    expect(g('stove', 'Heizkessel'), 'heizkessel');
    expect(g('wardrobe', 'Fahrstuhl, außer Betrieb'), 'fahrstuhl');
    expect(g('desk', 'Empfang mit dem Telefon'), 'telefontisch');
    expect(g('crate', 'Umzugskisten'), 'umzugskisten');
    expect(g('counter', 'Bord mit siebzehn Tassen'), 'tassenbord');
    expect(g('fridge', 'Kühlschrank mit Zetteln'), 'zettelkuehlschrank');
    // Die einfachen Namen behalten ihre bisherige Zeichnung.
    expect(g('fridge', 'Kühlschrank'), isNull);
    expect(g('statue', 'Statue'), isNull);
  });

  test('Jede Gestalt aus den Akten hat eine Höhe', () {
    for (final e in gestaltHoehen.entries) {
      expect(e.value, inInclusiveRange(0, 3), reason: e.key);
    }
  });

  test('Die Gestalt ändert nie, ob ein Ding blockiert', () {
    final p = PropDef(type: 'cabinet', x: 1, y: 1, gestalt: 'sonnenliege');
    expect(p.spec.blocks, isTrue);
    expect(p.hoehe, gestaltHoehen['sonnenliege']);
  });

  test('Einrichtung des Freibads', () {
    String? g(String typ, String name) => gestaltNach(typ: typ, id: 'ding', name: name);
    expect(g('statue', 'Sprungturm mit dem Zehner'), 'bad_turm');
    expect(g('statue', 'Leiter zum Sprungturm'), 'bad_turmleiter');
    expect(g('crate', 'Schild am Turm'), 'bad_kette');
    expect(g('statue', 'Sprungbrett, drei Meter'), 'bad_dreimeter');
    expect(g('statue', 'Sprungbrett, ein Meter'), 'bad_einmeter');
    expect(g('statue', 'Sonnenschirm, gelb'), 'bad_schirm_gelb');
    expect(g('statue', 'Sonnenschirm mit Fransen'), 'bad_schirm');
    // Was unter dem Schirm steht, ist keiner.
    expect(g('sofa', 'Liegestuhl unter dem Sonnenschirm'), 'sonnenliege');
    expect(g('wardrobe', 'Badekabine eins'), 'bad_kabine');
    expect(g('clock', 'Große Stoppuhr'), 'bad_stoppuhr');
  });

  test('Einrichtung der Schule', () {
    String? g(String typ, String name, [String id = 'ding']) => gestaltNach(typ: typ, id: id, name: name);
    expect(g('desk', 'Schultisch von Milo'), 'schul_tisch');
    expect(g('cabinet', 'Tafel, linker Flügel'), 'schul_tafel');
    expect(g('cabinet', 'Tafel', 'tafel_2'), 'schul_tafel');
    expect(g('crate', 'Sprungkasten'), 'schul_kasten');
    expect(g('crate', 'Kleiner Sprungkasten'), 'schul_kasten_klein');
    expect(g('statue', 'Basketballkorb'), 'schul_korb');
    expect(g('cabinet', 'Landkarte von Hamburg'), 'schul_landkarte');
    expect(g('cabinet', 'Sternkarte mit achtundzwanzig Namen'), 'schul_sternkarte');
    expect(g('crate', 'Kurbel der Kuppel'), 'schul_kurbel');
    expect(g('table', 'Mensatisch am Fenster'), 'schul_mensatisch');
    // Das große Fernrohr der Sternwarte ist nicht das kleine auf dem Dreibein.
    expect(g('statue', 'Großes Fernrohr auf einem Sockel'), 'schul_teleskop');
  });

  test('Einrichtung des Theaters', () {
    String? g(String typ, String name) => gestaltNach(typ: typ, id: 'ding', name: name);
    expect(g('seat', 'Reihe drei, rote Samtsitze'), 'theatersitze');
    expect(g('cabinet', 'Bühnenvorhang'), 'theatervorhang');
    expect(g('cabinet', 'Gemalter Himmel'), 'himmelwand');
    expect(g('crate', 'Souffleurkasten'), 'souffleurkasten');
    expect(g('cabinet', 'Schneemaschine'), 'schneemaschine');
    expect(g('cabinet', 'Pausengong'), 'pausengong');
    expect(g('counter', 'Kassenhäuschen'), 'kassenhaus');
    expect(g('bed', 'Bett der Frau Holle'), 'hollebett');
    expect(g('desk', 'Lesepult'), 'lesepult');
  });

  test('Am Hafen', () {
    String? g(String typ, String name) => gestaltNach(typ: typ, id: 'ding', name: name);
    expect(g('cabinet', 'Rettungsring am Ständer'), 'rettungsring');
    expect(g('desk', 'Steuerrad der Barkasse'), 'steuerrad');
    expect(g('crate', 'Poller mit Tau'), 'hafenpoller');
    expect(g('crate', 'Fischkiste'), 'fischkiste');
    expect(g('crate', 'Kisten mit frischem Fisch'), 'fischkiste');
    expect(g('cabinet', 'Schiffsglocke'), 'schiffsglocke');
    expect(g('crate', 'Teppichstapel'), 'teppichstapel');
    expect(g('crate', 'Stapel alter Teppiche'), 'teppichstapel');
    expect(g('crate', 'Gerollter Teppich'), 'teppichrolle');
    expect(g('crate', 'Schiffsdiesel, grün'), 'schiffsdiesel');
    expect(g('desk', 'Pult mit dem Schlüssel der Maschine'), 'maschinenpult');
    expect(g('statue', 'Kopf vom Tretschwan'), 'schwanenhals');
  });

  test('Auf der Straße', () {
    String? g(String typ, String name, [String id = 'ding']) => gestaltNach(typ: typ, id: id, name: name);
    for (final n in ['Schneehaufen vor der Werkstatt', 'Schneehaufen im Schatten']) {
      expect(g('crate', n), 'schneehaufen', reason: n);
    }
    expect(g('crate', 'Fahrrad auf dem Montageständer'), 'fahrrad_montage');
    expect(g('crate', 'Fahrrad, frisch geputzt'), 'fahrrad');
    expect(g('crate', 'Fahrrad mit Korb, eingeschneit'), 'fahrrad_schnee');
    expect(g('crate', 'Fahrrad mit Korb'), 'fahrrad_korb');
    expect(g('crate', 'Fahrrad ohne Sattel'), 'fahrrad_sattellos');
    expect(g('crate', 'Fahrradschloss'), isNull);
    // Beide heißen in den Karten noch `kamera_1_…`, gemeint ist das Fernrohr.
    expect(g('tv', 'Fernrohr', 'kamera_1_fernrohr'), 'fernrohr');
    expect(g('tv', 'Münzfernrohr', 'kamera_1_muenzfernrohr'), 'muenzfernrohr');
  });

  test('Schränke zeigen, was sie hüten', () {
    String? g(String typ, String name) => gestaltNach(typ: typ, id: 'ding', name: name);
    for (final n in ['Schlüsselschrank', 'Schlüsselbrett', 'Schrank mit Schlüsseln', 'Pinnwand mit den Schlüsseln']) {
      expect(g('cabinet', n), 'schluesselbrett', reason: n);
    }
    expect(g('cabinet', 'Aktenschrank mit den Schlüsseln'), 'aktenschrank');
    expect(g('cabinet', 'Schrank mit Werkzeug'), 'werkzeugschrank');
    expect(g('cabinet', 'Notenschrank'), 'notenschrank');
    expect(g('cabinet', 'Schließfächer'), 'schliessfaecher');
    expect(g('tree', 'Kahler Birnbaum'), 'kahler_baum');
    expect(g('tree', 'Birnbaum'), isNull);
  });
}
