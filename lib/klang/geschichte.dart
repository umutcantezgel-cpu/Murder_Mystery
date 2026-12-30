import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:mordakte_klang/mordakte_klang.dart' show musikNurGross, musikZweispurig;

import 'klang.dart';
import 'quellen.dart';
import 'regie.dart';
import 'stadtklang.dart';

/// Was in einem Kapitel der großen Geschichte gerade geschieht. Danach richtet
/// sich die Musik ([kapitelKlang]).
enum Kapitelszene {
  /// Übersicht der Geschichte, Kapitelbild, Zwischenszene.
  titel,

  /// Auf der Karte unterwegs, suchen, mit Leuten am Rande reden. Vier Fassungen
  /// der Akte (auf dem Handy drei) wechseln sich mit Pausen ab, damit eine Stunde
  /// lang ist und nicht dieselben zwei Minuten.
  erkunden,

  /// Vorlesen, Schriftstücke ansehen, in Ruhe mit jemandem reden.
  gespraech,

  /// Befragung mit Nachhaken und Beweisen. `druck` blendet die zweite Spur ein.
  verhoer,

  /// Rätsel, Zeitleiste, Fakten kombinieren.
  raetsel,

  /// Büro der Detektei, Dienstbücher, Archiv.
  archiv,

  /// Das Nachtradio sendet.
  nachtradio,

  /// Die Gegenseite: Kontor, Schattenrisse, wer das Blatt hingelegt hat.
  kontor,

  /// Gegenüberstellung: Der Name fällt.
  anklage,

  /// Rückblende zur Tat.
  tat,

  /// Das ganze Blatt wird vorgelesen.
  gestaendnis,

  /// Silvester auf der Tannenhöhe: Alle acht Welten sind im Studio. `druck`
  /// lässt den Zeiger auf Mitternacht zulaufen.
  live,

  /// Jemand spricht auf Sendung und darf nicht abbrechen. Der Walzer des
  /// Kontors, zum ersten Mal ohne Schnitte. `druck` wie im Verhör.
  ohneSchnitt,

  /// Das Filmplakat am Ende eines Kapitels: Es ist geschafft, der Regen lässt nach.
  abspann,

  /// Bei Nacht in einem fremden Haus. `druck` steht für die Wachen: 0 ahnungslos,
  /// 0,4 misstrauisch, 1 hinter einem her.
  schleichen,
}

/// Welche Schleichmusik zu welchem Haus: alte Mauern mit Cembalo, der Sand mit
/// Oud, Neon und Sendehaus mit Synthbass. Auf dem Handy klingt überall die erste.
String _schleichen(String? akte) => switch (akte) {
  _ when _handy => 'schleichen',
  'schlosskeller' || 'gewoelbe' || 'ravensmoor' || 'maskenball' => 'schleichen_haus',
  'zartbitter' => 'schleichen_schoko',
  'siegel' => 'schleichen_sand',
  'blue_palm' || 'sendeschluss' => 'schleichen_neon',
  _ => 'schleichen',
};

/// Welches Verhör zu welcher Akte klingt: alte Häuser, Bars und Züge, Freunde
/// und Nachbarn, die Ausgrabung. Ohne Akte das Verhör der großen Geschichte.
String _verhoer(String? akte) => switch (akte) {
  'gewoelbe' || 'ravensmoor' || 'maskenball' => 'verhoer_schloss',
  'nachtexpress' || 'blue_palm' || 'sendeschluss' => 'verhoer_nacht',
  'schlosskeller' || 'abendfrieden' || 'zartbitter' => 'verhoer_garten',
  'siegel' => 'verhoer_siegel',
  _ => 'verhoer',
};

/// Verhöre mit eigener Musik, auf Handys mit der ihrer Akte: Marcy Ellison steht
/// im Treppenhaus, und ihre Sendung steht mit da. Herr Nachtweih kann nicht
/// lügen, und vierzig Uhren hören zu. Am Ende des Nachtexpress reden drei
/// Frauen: Ruby im Keller ihres Klaviers, Greta an der Maschine, Miss Wren.
/// Hat ein Kapitel zwei Verhöre, steht die Kennung des Verhörs dahinter.
const Map<String, String> kapitelVerhoer = {
  'geschichte_04': 'verhoer_treppe',
  'geschichte_05': 'verhoer_museum',
  'nachtexpress_07': 'verhoer_ruby',
  'nachtexpress_08': 'verhoer_greta',
  'nachtexpress_09': 'verhoer_wren',
  'geschichte_06/v_enzo': 'verhoer_enzo',
  'geschichte_06/v_zirngibl': 'verhoer_zirngibl',
  // Frau Sacht sagt den letzten Ton, bevor man ihn spielen kann.
  'geschichte_07': 'verhoer_fluestern',
  // Herr Kubin ist gar nicht im Fahrstuhl.
  'geschichte_08': 'verhoer_fahrstuhl',
  // Herr Habicht klopft das ganze Haus ab, immer mit demselben verstimmten Ton.
  'geschichte_09': 'verhoer_habicht',
  // Herr Prange marschiert, und der Pausengong widerspricht ihm. Herr Matuschek fängt ein Lied an und hämmert lieber.
  'geschichte_21/v_prange21': 'verhoer_prange',
  'geschichte_21/v_holger21': 'verhoer_igel',
  // Fünf Schläge, fünf Buchstaben, und der Stift hängt an einer Schnur.
  'geschichte_23': 'verhoer_pforte',
  // Tjark sagt nur Moin, und bei Frau Tams ist alles Hering.
  'geschichte_24/v_tjark24': 'verhoer_moin',
  'geschichte_24/v_wiebke24': 'verhoer_hering',
  'sendeschluss_03': 'verhoer_hedda',
  'sendeschluss_04': 'verhoer_voss',
  // Karl war es noch nie, Poldi hat etwas versprochen, Vera sitzt im Dunkeln, und Frau Falk sagt nur wahre Sätze.
  'sendeschluss_05': 'verhoer_karl',
  'sendeschluss_06': 'verhoer_poldi',
  'sendeschluss_07': 'verhoer_vera',
  'sendeschluss_09': 'verhoer_falk',
  // Viv sucht die zweite Strophe, Dale gibt die Hand zweimal, und Frank zählt nur bis zwei.
  'blue_palm_03/v_viv': 'verhoer_viv',
  'blue_palm_05': 'verhoer_dale',
  'blue_palm_07': 'verhoer_frank',
  // Ferdinand findet alles interessant, Rosalie hört vor dem letzten Ton auf, Florentin verpasst jeden Zug, Valentin
  // zählt bis drei, bei Philippa antwortet immer noch jemand, und Kaspar muss heizen.
  'zartbitter_01': 'verhoer_ferdinand',
  'zartbitter_02': 'verhoer_rosalie',
  'zartbitter_03': 'verhoer_florentin',
  'zartbitter_04': 'verhoer_valentin',
  'zartbitter_05': 'verhoer_philippa',
  'zartbitter_06': 'verhoer_kaspar',
  'zartbitter_08': 'verhoer_kaspar',
  // Tazio zählt alles mit, auch die Fragen. Fiammetta redet, solange der Pinsel läuft, und in den Pausen meldet sich ein Esel.
  'maskenball_02': 'verhoer_tazio',
  'maskenball_03': 'verhoer_fiammetta',
  'maskenball_04': 'verhoer_ginevra',
  'maskenball_05': 'verhoer_aurora',
  'maskenball_06': 'verhoer_feranis',
  'maskenball_07': 'verhoer_feranis',
};

/// Verhöre, die leiser spielen als die anderen. Bei Vera lebt alles davon, dass fast nichts da ist. Steht ein Kapitel
/// davor, gilt es nur dort: Am Tisch der Schokoladenfabrik wird Kaspar nicht verhört, sondern überredet.
const Map<String, double> verhoerPegel = {'verhoer_vera': 0.4, 'zartbitter_08/verhoer_kaspar': 0.4};

/// Szenen, die der Kern als Verhör führt und die keins sind. Wer im
/// Souffleurkasten sitzt, hört Marlies und hundertelf Leute, sonst nichts.
const Set<String> verhoerStumm = {'geschichte_07/v_buehne'};

/// Schauplätze mit eigener Musik zum Umsehen, auf Handys mit der ihrer Akte.
const Map<String, String> ortMusik = {'museum': 'museum', 'paris': 'paris', 'bahnhof': 'bahnhof', 'haus': 'einer_mehr', 'theater': 'kammerspiele', 'hanghaus': 'donnerstag', 'brueckenstrasse': 'tauwetter', 'kleingarten': 'unterwegs', 'hafen': 'fruehstueck', 'burg_juni': 'geleucht', 'freibad': 'freibad', 'see': 'windstille', 'schule': 'sieben_b', 'museum_herbst': 'alle_lachen', 'hanghaus_martin': 'mit_mir', 'hafen_winter': 'ohne_absender'};

/// Handys haben die vierten Stücke, [kapitelVerhoer] und [ortMusik] nicht dabei (`musikNurGross`).
bool get _handy => istHandy;

/// Kapitel, in denen es anders klingt als sonst in ihrer Akte: Zuerst wird
/// gefeiert, am Morgen danach ist der Sturm vorbei. Gilt auch auf der Karte.
const Map<String, String> kapitelOrt = {
  'schlosskeller_01': 'atmo_fest',
  'schlosskeller_09': 'atmo_morgen',
  'gewoelbe_01': 'atmo_fest',
  'gewoelbe_07': 'atmo_schnee',
  'gewoelbe_08': 'atmo_schnee',
  'gewoelbe_09': 'atmo_tafel',
  'ravensmoor_01': 'atmo_tafel',
  // Der Sturm ist vorbei, im Kamin brennt es noch.
  'ravensmoor_05': 'atmo_salon',
  'ravensmoor_06': 'atmo_moor',
  'ravensmoor_07': 'atmo_moor',
  'ravensmoor_08': 'atmo_moor',
  'ravensmoor_09': 'atmo_gefaengnis',
  // Der Brief wird im Besuchszimmer gelesen, draußen ruft ein Händler.
  'siegel_09': 'atmo_kairo',
  // Noch leben alle, und jemand spielt Akkordeon.
  'abendfrieden_01': 'atmo_gartenfest',
  // Das Gewitter ist vorbei, es tropft noch, und hinter der Hecke brummt der Rindenmulch.
  'abendfrieden_04': 'atmo_gartennacht',
  'abendfrieden_05': 'atmo_gartennacht',
  'abendfrieden_06': 'atmo_gartennacht',
  // Noch fährt er. Danach steht er im Schnee, siehe [kapitelGrund].
  'nachtexpress_01': 'atmo_zug',
  // Am Nachmittag wird noch genagelt und gepfiffen. Der Eisregen kommt um fünf.
  'sendeschluss_01': 'atmo_probe',
  // Vierundzwanzig Glühbirnen, und im Flur zählt Voss.
  'sendeschluss_07': 'atmo_spiegel',
  'nachtexpress_08': 'atmo_zug',
  // Der Hurrikan steht über dem Motel, bis um vier das Auge kommt.
  'blue_palm_02': 'atmo_hurrikan',
  'blue_palm_03': 'atmo_hurrikan',
  'blue_palm_04': 'atmo_hurrikan',
  'blue_palm_05': 'atmo_hurrikan',
  'blue_palm_06': 'atmo_auge',
  'blue_palm_07': 'atmo_auge',
  'blue_palm_08': 'atmo_regen',
  'blue_palm_09': 'atmo_nachsturm',
  // Das rote Licht brennt, und hundert Leute atmen so leise sie können.
  'geschichte_11': 'atmo_rotlicht',
  'geschichte_12': 'atmo_neujahr',
  // Am Samstagnachmittag läuft jedes Band. Nach der Tat steht alles, nur der Kessel atmet, und am sechsten Januar nicht einmal der.
  'zartbitter_01': 'atmo_schokotag',
  'zartbitter_03': 'atmo_schokonacht',
  'zartbitter_04': 'atmo_schokonacht',
  'zartbitter_05': 'atmo_schokonacht',
  'zartbitter_06': 'atmo_schokonacht',
  'zartbitter_07': 'atmo_schokonacht',
  'zartbitter_08': 'atmo_schokonacht',
  'zartbitter_09': 'atmo_schokokalt',
  // Der Kanal ist über seine Ufer gestiegen und sieht sich im Haus um.
  'maskenball_03': 'atmo_hochwasser',
  'maskenball_04': 'atmo_hochwasser',
  'maskenball_05': 'atmo_hochwasser',
  'maskenball_06': 'atmo_hochwasser',
  'maskenball_07': 'atmo_hochwasser',
};

/// Was sich mitten im Kapitel ändert: Hat der Spieler das Merkmal erreicht,
/// klingt der Ort so. Das letzte erreichte gilt, `null` heißt wieder wie sonst.
const Map<String, List<(String, String?)>> kapitelWende = {
  'siegel_06': [('ereignis:e_wind', 'atmo_sandsturm'), ('ereignis:e_ruhe', null)],
  // Fünf Uhr, der Himmel ist rosa.
  'abendfrieden_06': [('ereignis:e_bahnen', 'atmo_gartenfrueh')],
  // Der Zug fährt in die Wehe.
  'nachtexpress_01': [('ereignis:e_schnee', 'atmo_schneezug')],
  // Zehn Minuten Dunkelheit, zum zweiten Mal.
  'nachtexpress_06': [('ereignis:e_ruck', 'atmo_zugdunkel'), ('ereignis:e_licht', null)],
  // Er rollt wieder, und einen Tag später steht er unter einem Glasdach.
  'nachtexpress_07': [('ereignis:e_rollt', 'atmo_zug')],
  'nachtexpress_08': [('ereignis:e_paris', 'atmo_bahnsteig')],
  // Um sechs gehen die Laternen an, und es schneit nicht mehr.
  'nachtexpress_09': [('ereignis:e_abend', 'atmo_parisabend')],
  'sendeschluss_01': [('ereignis:e_umschlag', 'atmo_studio')],
  // „Bitte warten“: vier Töne aus jedem Lautsprecher, bis ein Tierfilm läuft.
  'sendeschluss_02': [('ereignis:e_tot', 'atmo_sendepause'), ('ereignis:e_film', null)],
  // Die Birnen sind herausgedreht. Später wird es vor vierzehn Millionen still, und
  // die Musik kommt erst wieder, wenn jemand etwas sagt.
  'sendeschluss_07': [
    ('griff:spiegel.lampe4', 'atmo_dunkelmaske'),
    ('ereignis:e_alle', 'atmo_studio'),
    ('ereignis:e_sendung', 'atmo_lautlos'),
    ('thema:voss_gut7', 'atmo_studio'),
    ('thema:karl_gegruesst', 'atmo_studio'),
    ('thema:vera_nacht', 'atmo_studio'),
    ('thema:thea_bleiben', 'atmo_studio'),
    ('griff:telefon8.kassel8', 'atmo_studio'),
    ('ereignis:e_dunkel', 'atmo_lautlos'),
  ],
  // Licht aus, Vorhang zu. Man hört nur, wie es auf Blech tropft.
  'sendeschluss_09': [
    ('ereignis:e_dunkel9', 'atmo_blech'),
    ('thema:vera_bild9', null),
    ('thema:vera_wer9', null),
    ('thema:vera_strafe', null),
    ('thema:oschmann_lassen', null),
    ('griff:tuer9.brief9', null),
  ],
  // Der Saal raschelt, der Vorhang fällt zu früh, im zweiten Teil atmet niemand
  // laut, und wenn die Stühle leer sind, hört man die Bühne selbst.
  'geschichte_07': [('ereignis:akt2', 'atmo_saalstill'), ('ereignis:kaffee7', 'atmo_leerbuehne')],
  // Um sechs saß noch niemand da. Um elf sind alle still, denn das Radio ist live.
  'geschichte_08': [('ereignis:suppe8', 'atmo_tafel'), ('ereignis:live8', null)],
  // Sechs Fahrten lang füllt sich das Haus. Dazwischen fällt der Strom aus, und
  // am Ende geht die rote Lampe an.
  'geschichte_10': [('ereignis:dunkel10', 'atmo_dunkelmaske'), ('ereignis:licht10', null), ('ereignis:fahrt6', 'atmo_hundert'), ('ereignis:rotlicht10', 'atmo_rotlicht')],
  // Hundert Leute an einem Kabel, und niemand muss mehr leise sein.
  'geschichte_11': [('ereignis:tau11', 'atmo_hundert'), ('ereignis:zehnter11', null)],
  // Erst läuten alle Glocken der Stadt, dann schlafen hundert Leute auf
  // Klappstühlen, und dann wird es hell.
  'geschichte_12': [('ereignis:muede12', 'atmo_hundertschlafen'), ('ereignis:morgen12', 'atmo_neujahrsmorgen')],
  // Aus dem Kasten sieht man nur Schuhe und hört alles.
  'geschichte_14': [('ereignis:koenig14', 'atmo_saalstill'), ('ereignis:maskeab14', null)],
  // Nachts schlafen die Vögel, und die Rinnen sind fertig.
  'geschichte_15': [('ereignis:schluss15', 'atmo_altstadt_abend')],
  // Um drei ist das Wasser fort und der Schlick knistert. Mit der Flut kommt der Abend.
  'geschichte_16': [('ereignis:niedrig16', 'atmo_hafenebbe'), ('ereignis:zurueck16', 'atmo_hafenabend')],
  // Die letzte Frostnacht im Mai, und ein Morgen mit weißem Gras.
  'geschichte_17': [('ereignis:abend17', 'atmo_gartennacht'), ('ereignis:morgen17', 'atmo_gartenfrueh'), ('ereignis:gefunden17', null)],
  // Die Nacht vor dem Fest: Käuzchen, ein Brunnen, und irgendwo geht eine Tür.
  'geschichte_18': [('ereignis:abend18', 'atmo_burgnacht'), ('ereignis:morgen18', null)],
  // Fünfundsiebzig Jahre lang war es hier um drei am lautesten. Heute hören
  // dreihundert Leute auf einmal auf, und abends gehören die Grillen dazu.
  'geschichte_19': [('ereignis:ansage19', 'atmo_freibadstill'), ('ereignis:sprung19', null), ('ereignis:abend19', 'atmo_freibadabend')],
  // Mitten auf dem See geht die Maschine aus, und auf einmal hört man, wie groß er
  // ist. Morgens gehört er den Vögeln, und am Steg wartet der Garten der Pension.
  'geschichte_20': [('ereignis:minute20', 'atmo_seestill'), ('ereignis:morgen20', 'atmo_seefrueh'), ('ereignis:steg20', 'atmo_pensionsgarten')],
  // Abends gehört die Schule den Grillen, und das Dach steht offen.
  'geschichte_21': [('ereignis:nacht21', 'atmo_sternnacht')],
  // Wenn es draußen blau wird, ist Herr Nachtweih wieder ganz er selbst, und das Haus auch.
  'geschichte_22': [('ereignis:uhr22', 'atmo_museum')],
  // Nach der längsten Nacht des Jahres liegt der Schnee so hoch wie die Klingel.
  'geschichte_23': [('ereignis:sieben23', 'atmo_schneemorgen')],
  // In der längsten Nacht des Jahres schläft der Hafen, und das Eis klingelt weiter. Auf dem
  // Strom ist dann nur noch Wasser, und daneben eine Wand aus Eisen.
  'geschichte_24': [('ereignis:einwurf24', 'atmo_hafennacht'), ('ereignis:aufbruch24', null), ('ereignis:schiff24', 'atmo_laengsseits'), ('ereignis:zurueck24', null)],
  // Erst Möwen, dann das summende Schild, dann singt Viv gegen den Wind.
  'blue_palm_01': [('ereignis:e_bruecke', 'atmo_neon'), ('ereignis:e_beifall', 'atmo_hurrikan')],
  // Der Regen kommt zurück, und Frank und die zweite Tasse sitzen im Wagen.
  'blue_palm_07': [('ereignis:e_zurueck', 'atmo_wagen'), ('ereignis:e_hinein', 'atmo_hurrikan')],
  // Auf einmal ist es still, und diesmal bleibt es so.
  'blue_palm_08': [('ereignis:e_sieben', 'atmo_nachsturm')],
  // Es wird dunkel, und die Bänder gehen aus.
  'zartbitter_01': [('ereignis:e_kakao', 'atmo_schokolade')],
  // Zwanzig Minuten lang sieht niemand seine eigene Hand. Nach Mitternacht steht die Fabrik still.
  'zartbitter_02': [('ereignis:e_nebel', 'atmo_schokonebel'), ('ereignis:e_klar', null), ('ereignis:e_fund', 'atmo_schokonacht')],
  // Sechs Uhr: Das Tor geht auf, und davor steht sehr viel Vorfreude.
  'zartbitter_07': [('ereignis:e_tor', 'atmo_schokofrueh')],
  // Beim Wort „Stall“ geht die Sonne auf. Am sechsten Januar sagt es in den Rohren wieder „Klonk“.
  'zartbitter_08': [('ereignis:e_stall', 'atmo_schokolade')],
  'zartbitter_09': [('ereignis:e_klonk', 'atmo_schokolade')],
  // Vom hellen Steg hinein in ein Haus, in dem gehämmert und gerührt wird. Wenn die Lampen brennen, klingt es wie am Abend selbst.
  'maskenball_01': [('ereignis:e_melden', 'atmo_palazzotag'), ('ereignis:e_lampe', null)],
  // Draußen auf dem Steg kommt das Wasser.
  'maskenball_02': [('ereignis:e_auftrag', 'atmo_hochwasser')],
};

/// Orte, an denen die Filmmusik ganz schweigt, solange man sich umsieht oder
/// redet. Im dunklen Zug ist wichtig, was man wirklich hört, und vor dem
/// Spiegel, wer als Erster etwas sagt.
const Set<String> ohneMusik = {'atmo_zugdunkel', 'atmo_dunkelmaske', 'atmo_lautlos', 'atmo_blech', 'atmo_saalstill'};

/// Kapitel, in denen beim Umsehen eigene Stücke laufen, und ab welchem Merkmal
/// (`null` von Anfang an, das letzte erreichte gilt): zuerst das erste, nach
/// einer Pause das nächste. Eine leere Liste ist Stille, und die ist Absicht.
/// Handys überspringen, was sie nicht dabeihaben (`musikNurGross`); bleibt
/// nichts übrig, klingt es wie sonst.
const Map<String, List<(String?, List<String>)>> kapitelMusik = {
  // Die Stühle werden gezählt. Im Dunkeln hört man nur sich selbst, und wenn
  // Hedda und Rosi nebeneinander tippen, gehört der Abend ihnen.
  'geschichte_10': [
    (null, ['hundert_stuehle', 'detektei_spur', 'bahnhof']),
    ('ereignis:dunkel10', []),
    ('ereignis:licht10', ['hundert_stuehle', 'detektei_spur', 'bahnhof']),
    ('ereignis:begegnung10', ['donnerstag', 'hundert_stuehle', 'einer_mehr']),
    ('ereignis:zwoelf10', ['fuenf_leitungen', 'donnerstag', 'detektei_abend']),
    ('ereignis:hundert10', ['hundert_stuehle', 'fuenf_leitungen']),
    ('ereignis:rotlicht10', []),
  ],
  // Auf Sendung. Solange eine Gondel in der Mitte hängt, denkt auch die Musik
  // nach. Vierzig Sekunden lang sagt eine ganze Stadt nichts, und danach ziehen
  // hundert Leute zu ihrem eigenen Lied.
  'geschichte_11': [
    (null, ['live', 'fuenf_leitungen']),
    ('ereignis:haelt11', ['nachdenken', 'ohne_schnitt']),
    ('ereignis:schnitt11', []),
    ('ereignis:leuchten11', ['fuenf_leitungen', 'nachdenken']),
    ('ereignis:dran11', ['nachdenken']),
    ('ereignis:satz11', []),
    ('ereignis:donnerstag11', ['nachdenken']),
    ('ereignis:hand11', ['ohne_schnitt']),
    ('ereignis:ziehen11', []),
    ('ereignis:ankunft11', ['live', 'hundert_stuehle']),
  ],
  // Nach Mitternacht wird es leiser, Seite für Seite.
  'geschichte_12': [
    (null, ['hundert_stuehle', 'danach']),
    ('ereignis:aus12', ['danach', 'hundert_stuehle', 'einer_mehr']),
    ('ereignis:offen12', ['donnerstag', 'danach']),
    ('ereignis:muede12', ['danach', 'nachdenken']),
    ('ereignis:morgen12', ['ganz', 'danach']),
  ],
  // Um acht klopft die Heizung ein Lied, da hat jede andere Musik Pause. „Zwei
  // Stühle“ spielt erst, wenn beide besetzt sind.
  'geschichte_13': [
    (null, ['einer_mehr', 'detektei_spur']),
    ('ereignis:vonwem13', ['danach', 'detektei_spur']),
    ('ereignis:kuchen13', ['einer_mehr', 'detektei_abend']),
    ('ereignis:frueh13', ['detektei_spur', 'einer_mehr']),
    ('ereignis:acht13', []),
    ('ereignis:wahl13', ['danach']),
    ('ereignis:klopft13', []),
    ('ereignis:bringt13', ['danach']),
    ('ereignis:neun13', []),
    ('ereignis:lied_zu_zweit13', ['zwei_stuehle']),
  ],
  // Ein Ball. Unter der Bühne wird es leise, und der König bekommt die Stille,
  // um die er zwanzig Jahre gebeten hat.
  'geschichte_14': [
    (null, ['bis_mitternacht', 'kammerspiele']),
    ('ereignis:zehn14', ['kammerspiele', 'detektei_spur']),
    ('ereignis:offen14', ['nachdenken', 'kammerspiele']),
    ('ereignis:liest14', ['danach', 'nachdenken']),
    ('ereignis:koenig14', []),
    ('ereignis:maskeab14', ['danach']),
    ('ereignis:mitternacht14', ['bis_mitternacht', 'danach']),
  ],
  // Erst tropft jede Rinne für sich. Vor dem Milchglas hört man nur noch sie,
  // und dann sagt jemand Guten Morgen.
  'geschichte_15': [
    (null, ['tauwetter', 'detektei_spur']),
    ('ereignis:gestanden15', ['nachdenken', 'tauwetter']),
    ('ereignis:brief15', ['tauwetter', 'nachdenken']),
    ('ereignis:annahme15', ['danach', 'nachdenken']),
    ('ereignis:elf15', []),
    ('ereignis:tuer15', ['tauwetter', 'zwei_stuehle']),
  ],
  // Bestellt ist ein Frühstück, und das Wasser ist da. Dann holt jemand Luft
  // vor dem letzten Wort. Solange die Ansage hinausgeht, ist es still, denn
  // alle warten auf Antwort. Auf der Bank am Kai liegen zwei Enden.
  'geschichte_16': [
    (null, ['fruehstueck', 'detektei_spur']),
    ('ereignis:sechs16', ['nachdenken', 'detektei_spur']),
    ('ereignis:stimme16', ['atempause', 'detektei_abend']),
    ('ereignis:niedrig16', ['nachdenken', 'detektei_abend']),
    ('ereignis:licht16', ['atempause', 'detektei_abend']),
    ('ereignis:ansage16', []),
    ('ereignis:antwort16', ['atempause', 'detektei_abend']),
    ('ereignis:zurueck16', ['fruehstueck', 'detektei_spur']),
    ('ereignis:brief16', ['atempause', 'danach', 'detektei_abend']),
    ('ereignis:knoten16', ['zwei_enden', 'danach', 'detektei_abend']),
  ],
  // Er läuft, so schnell er kann. Nachts steht das Loch offen und keiner sagt
  // etwas. Dann steigt jemand aus dem Taxi, die seit zwölf Jahren wartet, und
  // man hört, was Konrad gepfiffen hat.
  'geschichte_17': [
    (null, ['unterwegs', 'abendfrieden_spur']),
    ('ereignis:fragnicht17', ['nachdenken', 'abendfrieden_ruhig']),
    ('ereignis:nesseln17', ['abendfrieden_ruhig']),
    ('ereignis:nacht17', []),
    ('ereignis:treffen17', ['abendfrieden_spur']),
    ('ereignis:wer17', []),
    ('ereignis:morgen17', ['danach', 'abendfrieden_ruhig']),
    ('ereignis:gefunden17', ['unterwegs', 'abendfrieden_spur']),
    ('ereignis:anruf_o17', []),
    ('ereignis:taxi17', ['haltestellen', 'abendfrieden_ruhig']),
  ],
  // Der Burgwart fehlt. Unter der Burg klopft es, da schweigt alles andere. Erst
  // als zwei Leute im Fels dasselbe Lied im Kopf haben, hört man es ganz, und auf
  // dem Hof spielt es dann eine Kapelle, die sich freut.
  'geschichte_18': [
    (null, ['gewoelbe_ruhig', 'detektei_spur']),
    ('ereignis:abend18', ['geleucht', 'detektei_abend']),
    ('ereignis:klopft18', []),
    ('ereignis:rede18', ['dreimal', 'gewoelbe_ruhig']),
    ('ereignis:nacht18', []),
    ('ereignis:morgen18', ['gewoelbe_ruhig', 'geleucht']),
    ('ereignis:erzaehlt18', ['geleucht', 'gewoelbe_ruhig']),
    ('ereignis:tuer_e18', []),
    ('ereignis:treffen18', ['dreimal', 'gewoelbe_ruhig']),
    ('ereignis:heraus18', ['geleucht', 'detektei_abend']),
    ('ereignis:fest18', ['glueck_auf', 'gewoelbe_ruhig']),
    ('ereignis:schluss18', ['geleucht', 'detektei_abend']),
  ],
  // Hinter der Hecke zählt einer bis vier. Dann hält das ganze Bad die Luft an, und
  // die Musik auch. Danach kommt sie aus Bibis Verstärker, siehe [kapitelGeraete].
  'geschichte_19': [
    (null, ['freibad', 'detektei_spur']),
    ('ereignis:loch19', ['nummer_vier', 'detektei_spur']),
    ('ereignis:brief19', ['waldmeister', 'detektei_abend']),
    ('ereignis:bereit19', ['nummer_vier', 'detektei_spur']),
    ('ereignis:ansage19', []),
    ('ereignis:sprung19', ['freibad', 'detektei_spur']),
    ('ereignis:frage19', ['nummer_vier', 'detektei_abend']),
    ('ereignis:abend19', ['waldmeister', 'detektei_abend']),
    ('ereignis:milogibt19', []),
    ('ereignis:sonjasagt19', []),
    ('ereignis:unten19', ['von_hier', 'detektei_abend']),
  ],
  // Sechzig Sekunden im Dunkeln, und jede hat ihren Schlag, bis auf eine. Alles ist
  // aus derselben Melodie gemacht: Erst fehlt die zweite Stimme, am Ende ist sie da.
  'geschichte_20': [
    (null, ['windstille', 'detektei_spur']),
    ('ereignis:minute20', ['sechzig', 'detektei_spur']),
    ('ereignis:boot20', ['windstille', 'sechzig']),
    ('ereignis:gestehen20', []),
    ('m_zeit20', ['sechzig', 'detektei_abend']),
    ('ereignis:rudern20', ['nur_eine_decke', 'detektei_abend']),
    ('ereignis:morgen20', ['letzter_halt', 'windstille']),
  ],
  // Der Pausengong hat vier Töne, und auf jedem Schritt liegt der nächste knapp
  // daneben. Oben in der Kuppel wird er langsam. Vor der Klassentür ist es so still,
  // dass man Gisela wachsen hört, und dann kommen achtundzwanzig Sätze.
  'geschichte_21': [
    (null, ['sieben_b', 'detektei_spur']),
    ('ereignis:luke21', ['dreizehn_sprossen', 'detektei_spur']),
    ('ereignis:walter21', ['igel', 'dreizehn_sprossen']),
    ('ereignis:brett21', ['sieben_b', 'igel']),
    ('ereignis:tuer21', []),
    ('ereignis:saetze21', ['achtundzwanzig_saetze', 'sieben_b']),
    ('ereignis:nacht21', ['da_ist_er', 'dreizehn_sprossen']),
  ],
  // Vom Bild sind sieben Achtel da, also hat der Walzer sieben Takte, wo acht hingehören.
  // Der achte kommt erst, wenn der Rand wieder dran ist.
  'geschichte_22': [
    (null, ['alle_lachen', 'detektei_spur']),
    ('ereignis:uhr22', ['neununddreissig', 'alle_lachen']),
    ('ereignis:auktion22', ['zum_zweiten', 'neununddreissig']),
    ('ereignis:tor22', ['freies_ende']),
    ('ereignis:roehre22', ['zum_zweiten', 'freies_ende']),
    ('ereignis:hund22', ['alle_zehn', 'alle_lachen']),
  ],
  // Das Laternenlied bricht vor seinem letzten Ton ab, bis die Karte wieder ganz ist. Nachts
  // zählen die Rohre bis fünfzehn. Vor Heddas Sessel und kurz vor zwei Uhr elf ist es still.
  'geschichte_23': [
    (null, ['mit_mir', 'detektei_spur']),
    ('ereignis:licht23', ['fuhre_fuenfzehn', 'mit_mir']),
    ('ereignis:frei23', ['vierzehn_fuhren', 'fuhre_fuenfzehn']),
    ('ereignis:elf23', ['welche_zeile']),
    ('f_zehn23', []),
    ('ereignis:antwort23', ['welche_zeile', 'mit_mir']),
    ('ereignis:schieben23', ['fuhre_fuenfzehn', 'vierzehn_fuhren']),
    ('ereignis:zwei23', []),
    ('ereignis:torte23', ['vierzehn_fuhren', 'mit_mir']),
    ('ereignis:wo23', ['welche_zeile']),
    ('ereignis:drei23', ['angekommen', 'vierzehn_fuhren']),
  ],
  // Siebenundzwanzig Karten fallen in einen Kasten, und dann die achtundzwanzigste. Am Kai geben
  // alle Lampen dieselben vier Buchstaben. Während oben einer liest, ist es still, und das eine
  // Wort hört man erst, wenn er heruntersteigt. Am Schluss ist wieder nichts da als Schnee.
  'geschichte_24': [
    (null, ['ohne_absender', 'detektei_spur']),
    ('ereignis:einwurf24', ['laengste_nacht']),
    ('ereignis:morgen24', ['ohne_absender', 'detektei_spur']),
    ('ereignis:barfuss24', ['nachdenken', 'ohne_absender']),
    ('ereignis:aufbruch24', ['ohne_absender', 'laengste_nacht', 'detektei_spur']),
    ('ereignis:kasten24', ['laengste_nacht', 'nachdenken']),
    ('ereignis:weiter24', ['zwei_enden', 'ohne_absender']),
    ('ereignis:zug24', ['zwei_enden', 'atempause']),
    ('ereignis:aufstellen24', ['achtundzwanzig']),
    ('ereignis:schiff24', ['laengsseits']),
    ('ereignis:eimer24', []),
    ('ereignis:arne24', ['ein_wort']),
    ('ereignis:zurueck24', ['fruehstueck', 'ein_wort']),
    ('ereignis:danke24', ['ein_wort', 'danach']),
    ('ereignis:schluss24', []),
  ],
  // Die langen Fälle: Jedes Haus hat vier Stücke vom Krimiabend und drei nur für seine Kapitel. Wer im selben Haus eine Nacht
  // verbringt, soll hören, wie sie vergeht. Wo die Handlung den Atem anhält, tut es die Musik auch.
  'schlosskeller_03': [(null, ['neunzehn_loeffel', 'schlosskeller_spur', 'schlosskeller_ruhig'])],
  'schlosskeller_04': [
    (null, ['schlosskeller_nacht', 'neunzehn_loeffel', 'schlosskeller_ruhig']),
    ('ereignis:geben', ['neunzehn_loeffel', 'schlosskeller_ruhig', 'schlosskeller_spur']),
  ],
  'schlosskeller_05': [
    (null, ['schlosskeller_spur', 'schlosskeller_nacht', 'neunzehn_loeffel']),
    ('ereignis:brot', ['zwoelftes_brot', 'schlosskeller_nacht']),
  ],
  'schlosskeller_06': [
    (null, ['zwoelftes_brot', 'schlosskeller_spur', 'schlosskeller_nacht']),
    ('ereignis:platz_leer', ['zwoelftes_brot', 'schlosskeller_ruhig']),
  ],
  'schlosskeller_07': [(null, ['zwoelftes_brot', 'schlosskeller_nacht', 'schlosskeller_spur'])],
  'schlosskeller_08': [
    (null, ['schlosskeller_ruhig', 'zwoelftes_brot', 'schlosskeller_spur']),
    ('ereignis:can_fatma', ['zuckerguss', 'schlosskeller_ruhig']),
  ],
  'schlosskeller_09': [
    (null, ['zuckerguss', 'schlosskeller_ruhig', 'schlosskeller_spur']),
    ('ereignis:torte', ['zuckerguss', 'neunzehn_loeffel']),
  ],
  'gewoelbe_03': [(null, ['zwanzig_decken', 'gewoelbe_spur', 'gewoelbe_nacht'])],
  'gewoelbe_04': [
    (null, ['gewoelbe_ruhig', 'zwanzig_decken', 'gewoelbe_spur']),
    ('ereignis:gruen_war_es', ['spiegelverkehrt', 'gewoelbe_spur']),
  ],
  'gewoelbe_05': [
    (null, ['spiegelverkehrt', 'gewoelbe_spur', 'gewoelbe_ruhig']),
    ('ereignis:das_wort', ['zwanzig_decken', 'gewoelbe_nacht']),
    ('ereignis:stiefel_am_feuer', ['spiegelverkehrt', 'gewoelbe_nacht']),
  ],
  'gewoelbe_06': [
    (null, ['gewoelbe_nacht', 'spiegelverkehrt', 'gewoelbe_ruhig']),
    ('ereignis:aufgeschrieben', ['gewoelbe_nacht', 'zwanzig_decken']),
  ],
  'gewoelbe_07': [
    (null, ['gewoelbe_nacht', 'spiegelverkehrt']),
    ('ereignis:schnee7', ['sieben_spuren', 'gewoelbe_nacht']),
    ('ereignis:zettel7', ['zwanzig_decken', 'gewoelbe_nacht']),
    ('ereignis:etwas_fehlt7', ['sieben_spuren']),
  ],
  'gewoelbe_08': [(null, ['sieben_spuren', 'gewoelbe_spur', 'gewoelbe_ruhig'])],
  'gewoelbe_09': [
    (null, ['zwanzig_decken', 'sieben_spuren', 'gewoelbe_ruhig']),
    ('ereignis:torte9', ['sieben_spuren', 'gewoelbe_ruhig']),
  ],
  // Im Dunkeln wartet das ganze Haus zehn Minuten, da wartet die Musik mit. Und das letzte Klirren aus dem Speisesaal hört man allein.
  'ravensmoor_04': [(null, ['gassenhauer', 'ravensmoor_spur', 'ravensmoor_ruhig'])],
  'ravensmoor_05': [
    (null, ['vier_minuten_ei', 'ravensmoor_spur', 'ravensmoor_nacht']),
    ('ereignis:e_tag', ['ravensmoor_ruhig']),
  ],
  'ravensmoor_06': [
    (null, ['ravensmoor_nacht', 'vier_minuten_ei', 'ravensmoor_spur']),
    ('ereignis:e_rose', ['ravensmoor_ruhig', 'ravensmoor_nacht']),
    ('ereignis:e_dunkel', []),
    ('ereignis:e_licht', ['ravensmoor_nacht', 'ravensmoor_spur']),
    ('ereignis:e_ende', []),
  ],
  'ravensmoor_07': [
    (null, ['gassenhauer', 'ravensmoor_spur', 'ravensmoor_ruhig']),
    ('ereignis:e_runde', ['ravensmoor_ruhig', 'vier_minuten_ei']),
    ('ereignis:e_bank', ['ravensmoor_nacht', 'ravensmoor_ruhig']),
    ('ereignis:e_kahn', ['silas_rudert', 'ravensmoor_ruhig']),
  ],
  'ravensmoor_08': [
    (null, ['vier_minuten_ei', 'ravensmoor_spur', 'gassenhauer']),
    ('ereignis:e_ertappt', ['ravensmoor_spur', 'ravensmoor_nacht']),
    ('ereignis:e_halle', ['ravensmoor_ruhig', 'ravensmoor_nacht']),
    ('ereignis:e_abreise', ['silas_rudert', 'ravensmoor_ruhig']),
  ],
  'ravensmoor_09': [
    (null, ['silas_rudert', 'ravensmoor_ruhig', 'ravensmoor_spur']),
    ('ereignis:e_bereit', []),
    ('ereignis:e_ganz', ['silas_rudert', 'ravensmoor_ruhig']),
    ('ereignis:e_vetter9', ['vier_minuten_ei', 'silas_rudert']),
    ('ereignis:e_schachtel', ['gassenhauer', 'vier_minuten_ei']),
    ('ereignis:e_hinaus', ['silas_rudert', 'ravensmoor_ruhig']),
  ],
  // Der Zug steht, und die Musik steht mit. Erst wenn er rollt, rollt sie auch.
  'nachtexpress_02': [
    (null, ['nachtexpress_ruhig', 'nachtexpress_spur']),
    ('ereignis:e_kalt', ['nachtexpress_nacht', 'nachtexpress_spur']),
    ('ereignis:e_salon', ['bis_an_die_fenster', 'nachtexpress_ruhig', 'nachtexpress_spur']),
  ],
  'nachtexpress_03': [(null, ['bis_an_die_fenster', 'nachtexpress_spur', 'nachtexpress_ruhig'])],
  'nachtexpress_04': [(null, ['nachtexpress_spur', 'bis_an_die_fenster', 'nachtexpress_nacht'])],
  'nachtexpress_05': [
    (null, ['nachtexpress_ruhig', 'nachtexpress_spur', 'bis_an_die_fenster']),
    ('ereignis:e_veilchen', ['veilchen', 'nachtexpress_ruhig', 'nachtexpress_nacht']),
  ],
  'nachtexpress_06': [
    (null, ['nachtexpress_nacht', 'veilchen', 'nachtexpress_spur']),
    ('ereignis:e_licht', ['nachtexpress_nacht', 'nachtexpress_ruhig']),
  ],
  'nachtexpress_07': [
    (null, ['nachtexpress_nacht', 'nachtexpress_spur']),
    ('ereignis:e_alle_raus', ['nachtexpress_spur', 'nachtexpress_ruhig']),
    ('ereignis:e_fraese', ['bis_an_die_fenster']),
    ('ereignis:e_rollt', ['er_rollt', 'nachtexpress_ruhig']),
  ],
  'nachtexpress_08': [
    (null, ['er_rollt', 'nachtexpress_spur', 'nachtexpress_ruhig']),
    ('ereignis:e_paris', ['paris', 'nachtexpress_ruhig']),
  ],
  // Im Auge des Sturms wird geflüstert. Vor der einen Frage und beim Vorlesen schweigt auch die Jukebox.
  'blue_palm_02': [(null, ['blue_palm_spur', 'vierzig_schwaene', 'blue_palm_ruhig'])],
  'blue_palm_03': [
    (null, ['vierzig_schwaene', 'blue_palm_spur', 'blue_palm_nacht']),
    ('ereignis:e_dunkel', ['blue_palm_nacht', 'blue_palm_ruhig']),
  ],
  'blue_palm_04': [(null, ['vierzig_schwaene', 'blue_palm_spur', 'blue_palm_ruhig'])],
  'blue_palm_06': [
    (null, ['frisch_gewaschen', 'blue_palm_ruhig']),
    ('ereignis:e_hammer', ['blue_palm_nacht', 'frisch_gewaschen']),
  ],
  'blue_palm_07': [
    (null, ['frisch_gewaschen', 'blue_palm_spur']),
    ('ereignis:e_zurueck', ['blue_palm_nacht', 'blue_palm_spur']),
    ('ereignis:e_viermal', []),
    ('ereignis:e_hinein', ['blue_palm_ruhig']),
  ],
  'blue_palm_08': [
    (null, ['blue_palm_ruhig', 'blue_palm_spur']),
    ('ereignis:e_vorlesen', ['blue_palm_ruhig', 'frisch_gewaschen']),
    ('ereignis:e_sieben', ['pelikan', 'blue_palm_ruhig']),
  ],
  'blue_palm_09': [
    (null, ['pelikan', 'blue_palm_ruhig', 'blue_palm_spur']),
    ('ereignis:e_umschlag', []),
    ('ereignis:e_sauber', ['frisch_gewaschen']),
    ('ereignis:e_band', []),
    ('ereignis:e_acht', ['pelikan', 'blue_palm_ruhig']),
    ('ereignis:e_warten9', ['frisch_gewaschen', 'blue_palm_ruhig']),
    ('ereignis:e_weg', ['pelikan', 'blue_palm_ruhig']),
  ],
  // Im dunklen Studio ist jede Pause echt. In Kapitel 7 schweigt vor der Kamera ohnehin alles ([ohneMusik]).
  'sendeschluss_02': [
    (null, ['klebeband_viereck', 'sendeschluss_spur', 'sendeschluss_ruhig']),
    ('ereignis:e_dunkel', []),
    ('ereignis:e_film', ['sendeschluss_nacht', 'sendeschluss_spur']),
    ('ereignis:e_vier', ['klebeband_viereck', 'sendeschluss_spur', 'sendeschluss_nacht']),
  ],
  'sendeschluss_03': [(null, ['klebeband_viereck', 'sendeschluss_spur', 'sendeschluss_nacht'])],
  'sendeschluss_04': [
    (null, ['leere_buegel', 'sendeschluss_spur', 'sendeschluss_nacht']),
    ('ereignis:e_brief', ['sendeschluss_ruhig', 'leere_buegel']),
    ('ereignis:e_uniform', []),
  ],
  'sendeschluss_05': [
    (null, ['sendeschluss_spur', 'leere_buegel', 'sendeschluss_nacht']),
    ('ereignis:e_kaut', ['sendeschluss_nacht']),
    ('ereignis:e_karl', ['leere_buegel', 'sendeschluss_ruhig']),
    ('ereignis:e_tuer', []),
  ],
  'sendeschluss_06': [
    (null, ['klebeband_viereck', 'sendeschluss_nacht', 'sendeschluss_spur']),
    ('ereignis:e_ansage', []),
    ('ereignis:e_achtzehn', ['sendeschluss_nacht', 'sendeschluss_ruhig']),
    ('ereignis:e_zwei_tassen', ['suppe_um_eins', 'sendeschluss_ruhig']),
  ],
  'sendeschluss_08': [
    (null, ['suppe_um_eins', 'sendeschluss_nacht', 'sendeschluss_ruhig']),
    ('ereignis:e_voss', []),
    ('ereignis:e_testbild', ['suppe_um_eins', 'sendeschluss_ruhig']),
  ],
  'sendeschluss_09': [
    (null, ['sendeschluss_ruhig', 'suppe_um_eins', 'sendeschluss_spur']),
    ('ereignis:e_frage9', ['suppe_um_eins', 'sendeschluss_ruhig']),
    ('ereignis:e_runde', ['klebeband_viereck', 'sendeschluss_spur', 'suppe_um_eins']),
    ('ereignis:e_schild', ['suppe_um_eins']),
  ],
  // Erst weiß niemand, was unter der Plane ist. Wenn sie weg ist, weiß es auch die Musik.
  'abendfrieden_02': [
    (null, ['keine_glocke', 'abendfrieden_spur', 'abendfrieden_ruhig']),
    ('ereignis:e_licht', ['abendfrieden_nacht', 'keine_glocke']),
  ],
  'abendfrieden_03': [
    (null, ['abendfrieden_spur', 'keine_glocke', 'abendfrieden_nacht']),
    ('ereignis:e_zurueck', ['abendfrieden_ruhig', 'keine_glocke']),
  ],
  'abendfrieden_04': [
    (null, ['abendfrieden_nacht', 'abendfrieden_spur', 'himmelblau']),
    ('ereignis:e_sagen', ['himmelblau', 'abendfrieden_ruhig', 'abendfrieden_nacht']),
  ],
  'abendfrieden_05': [
    (null, ['abendfrieden_spur', 'himmelblau', 'abendfrieden_nacht']),
    ('ereignis:e_alle_frei', ['abendfrieden_nacht', 'abendfrieden_ruhig']),
  ],
  'abendfrieden_06': [
    (null, ['abendfrieden_nacht', 'himmelblau', 'abendfrieden_spur']),
    ('ereignis:e_bahnen', ['himmelblau', 'abendfrieden_ruhig']),
  ],
  'abendfrieden_07': [
    (null, ['himmelblau', 'abendfrieden_ruhig']),
    ('ereignis:e_vorlesen', []),
    ('ereignis:e_dreizehn7', ['abendfrieden_ruhig']),
    ('ereignis:e_kasse', ['lehmofen', 'himmelblau']),
  ],
  'abendfrieden_08': [
    (null, ['lehmofen', 'abendfrieden_spur', 'abendfrieden_ruhig']),
    ('ereignis:e_klingeln8', []),
    ('ereignis:e_mit', ['abendfrieden_ruhig', 'lehmofen']),
  ],
  'abendfrieden_09': [(null, ['abendfrieden_ruhig', 'keine_glocke'])],
  // Im Sturm hört man nur den Sturm, und vor drei Wörtern nur, wie jemand Luft holt.
  'siegel_02': [('ereignis:e_vanille', ['vanille', 'siegel_nacht'])],
  'siegel_03': [
    (null, ['vanille', 'siegel_spur', 'siegel_nacht']),
    ('ereignis:e_eis', ['vanille', 'siegel_ruhig']),
  ],
  'siegel_04': [(null, ['siegel_spur', 'vanille', 'siegel_ruhig'])],
  'siegel_05': [
    (null, ['siegel_spur', 'siegel_nacht', 'siegel_ruhig']),
    ('ereignis:e_hunger', ['vanille', 'siegel_ruhig']),
    ('ereignis:e_faden', ['siegel_nacht', 'siegel_spur']),
  ],
  'siegel_06': [
    (null, ['einmal_je_minute', 'siegel_spur', 'siegel_nacht']),
    ('ereignis:e_wind', []),
    ('ereignis:e_ruhe', ['einmal_je_minute', 'siegel_nacht']),
    ('ereignis:e_guten_morgen', ['siegel_nacht']),
  ],
  'siegel_07': [
    (null, ['siegel_nacht', 'siegel_spur', 'einmal_je_minute']),
    ('ereignis:e_tafel', []),
    ('ereignis:e_nicht_hier', ['siegel_ruhig', 'siegel_nacht']),
  ],
  'siegel_08': [
    (null, ['siegel_spur', 'siegel_ruhig', 'vanille']),
    ('ereignis:e_abfahrt', ['zwei_doerfer', 'siegel_ruhig']),
  ],
  'siegel_09': [
    (null, ['zwei_doerfer', 'siegel_spur', 'siegel_ruhig']),
    ('ereignis:e_offen', ['siegel_ruhig']),
    ('blatt_siegel_ganz', []),
    ('ereignis:e_nach_dem_brief', ['siegel_ruhig']),
    ('ereignis:e_alle', ['vanille', 'zwei_doerfer']),
  ],
  // Im Nebel spielt niemand, und danach ist es erst wieder laut und dann sehr still.
  'zartbitter_02': [
    (null, ['zartbitter', 'zartbitter_ruhig']),
    ('ereignis:e_nebel', []),
    ('ereignis:e_klar', ['zartbitter_ruhig', 'zartbitter_spur']),
    ('ereignis:e_fund', []),
    ('ereignis:e_laternen', ['zartbitter_nacht', 'zartbitter_spur']),
    ('ereignis:e_zwoelf', ['zartbitter_nacht', 'zartbitter_ruhig']),
  ],
  // Balduin geht seine Runde, bis er vor Herrn Schmidt die Mütze abnimmt.
  'zartbitter_05': [
    (null, ['zart_runde', 'zartbitter_spur']),
    ('ereignis:e_geschmolzen', ['zartbitter_ruhig', 'zartbitter_nacht', 'zartbitter_spur']),
  ],
  // Zwanzig Löcher im Papier sind an der Wand lauter Sterne.
  'zartbitter_06': [
    (null, ['zartbitter_nacht', 'zartbitter_spur']),
    ('ereignis:e_sterne', ['zart_runde', 'zartbitter_nacht', 'zartbitter_spur']),
  ],
  'zartbitter_07': [
    (null, ['zartbitter_nacht', 'zartbitter_spur']),
    ('ereignis:e_alle', ['zart_stunde', 'zartbitter_nacht']),
    ('ereignis:e_tor', ['zart_stunde', 'zartbitter_ruhig']),
  ],
  // Das blaue Buch liest man in die Stille hinein, und das Wort „Stall“ auch. Wenn reihum alle ihr Säckchen öffnen, bleibt nur eine Spur.
  'zartbitter_08': [
    (null, ['zartbitter_ruhig', 'zartbitter_nacht']),
    ('ereignis:e_seite1', []),
    ('ereignis:e_seite2', ['zartbitter_ruhig', 'zartbitter_nacht']),
    ('ereignis:e_stall', []),
    ('ereignis:e_name', ['zart_runde', 'zartbitter_ruhig']),
    ('ereignis:e_reihum', ['zartbitter_ruhig']),
    ('raetsel:r_riss', ['zart_stunde']),
    ('ereignis:e_stiefel8', ['zart_stunde', 'zartbitter_ruhig']),
  ],
  // Der Kessel ist aus. Bis er wieder antwortet, gibt es keine Musik, nirgends in diesem Kapitel ([ganzStill]). Dann fängt sie
  // dort an, wo er angefangen hat: mit einem einzelnen „Klonk“. Vor dem schiefen Zahn hält noch einmal alles die Luft an.
  'zartbitter_09': [
    (null, []),
    ('ereignis:e_klonk', ['zart_klonk']),
    ('ereignis:e_und_ihre', ['zart_stunde', 'zart_klonk']),
    ('ereignis:e_koenig', ['zart_klonk', 'zartbitter']),
    ('ereignis:e_biss', []),
    ('ereignis:e_vier', ['zart_stunde', 'zartbitter_ruhig']),
  ],
  // Jemand kommt als jemand anders. Gegen Abend brennen die Kerzen, und wenn alle dieselbe Maske tragen, spielt die große Spieluhr.
  'maskenball_01': [
    (null, ['ball_vertretung', 'maskenball_ruhig']),
    ('ereignis:e_lampe', ['ball_furlana', 'ball_vertretung']),
    ('ereignis:e_rede', ['maskenball_ruhig', 'ball_furlana']),
    ('ereignis:e_neun', ['maskenball_nacht', 'maskenball_ruhig']),
    ('ereignis:e_masken', ['maskenball']),
    ('ereignis:e_ende', ['ball_furlana', 'maskenball_ruhig']),
    // Er kommt immer auf die Minute.
    ('ereignis:e_suche', []),
  ],
  // Vor der Decke sagt keiner etwas. Danach macht die Spieluhr zwanzig Striche.
  'maskenball_02': [
    (null, []),
    ('ereignis:e_decke', ['ball_striche', 'maskenball_nacht']),
    ('ereignis:e_klopfen', []),
    ('ereignis:e_alle', ['maskenball_nacht', 'ball_striche']),
    ('ereignis:e_statuen', ['maskenball_spur', 'ball_striche']),
    ('ereignis:e_wer', ['maskenball_ruhig', 'maskenball_spur']),
    ('ereignis:e_auftrag', ['maskenball_spur', 'maskenball_nacht']),
    ('ereignis:e_schritt', ['ball_striche']),
  ],
  // Acht Statuen: Die Musik hält an, wann sie will. Auf dem dunklen Steg hört man nur, was wirklich da ist.
  'maskenball_03': [
    (null, ['maskenball_ruhig', 'maskenball_spur']),
    ('ereignis:e_probe', ['ball_statuen']),
    ('ereignis:e_wie', ['ball_statuen', 'maskenball_spur']),
    ('ereignis:e_wade', ['ball_vertretung', 'maskenball_spur']),
    ('ereignis:e_esel', ['maskenball_ruhig', 'maskenball_nacht']),
    ('ereignis:e_steg', []),
    ('ereignis:e_boot', ['maskenball_spur', 'maskenball_nacht']),
    ('ereignis:e_tee', ['ball_striche', 'maskenball_ruhig']),
  ],
  // Erst ein Lied, das beim Komma stehen bleibt, dann das kleinste Theater von Venedig.
  'maskenball_04': [
    (null, ['maskenball_spur', 'maskenball_ruhig']),
    ('ereignis:e_ruder', ['ball_kork']),
    ('ereignis:e_schwimmt', ['ball_kork', 'maskenball_ruhig']),
    ('ereignis:e_fort', ['ball_vertretung']),
    ('ereignis:e_versteck', ['maskenball_ruhig', 'ball_onkel']),
    ('ereignis:e_besen', ['ball_onkel']),
    ('ereignis:e_onkel', ['maskenball_ruhig', 'ball_onkel']),
    ('ereignis:e_zucker', ['maskenball_nacht', 'ball_striche']),
  ],
  // Vor Mitternacht üben zwei dasselbe hohe C. Wenn es kommt, spielt niemand sonst, und danach geht Kerze um Kerze aus.
  'maskenball_05': [
    (null, ['maskenball_nacht', 'ball_striche']),
    ('ereignis:e_brauch', ['ball_vertretung', 'maskenball_spur']),
    ('ereignis:e_doktor', ['maskenball_ruhig', 'ball_vertretung']),
    ('ereignis:e_bettina', ['ball_hohes_c', 'maskenball_ruhig']),
    ('ereignis:e_sammeln', []),
    ('ereignis:e_nickt', ['ball_spiegel']),
    ('ereignis:e_weg', ['ball_spiegel', 'maskenball_nacht']),
    ('ereignis:e_zusammen', ['ball_striche', 'maskenball_ruhig']),
  ],
  // Womit die letzten vier beginnen. Die Wendungen kommen dazu, sobald ihre Drehbücher stehen.
  'maskenball_06': [(null, ['ball_neunter', 'maskenball_nacht'])],
  'maskenball_07': [(null, ['ball_kind', 'maskenball_ruhig'])],
  'maskenball_08': [(null, ['ball_auster', 'ball_kork'])],
  'maskenball_09': [(null, ['ball_asche', 'maskenball_ruhig'])],
};

/// Kapitel, in denen `[]` in [kapitelMusik] für alles gilt: auch im Gespräch, im Verhör und vor einem Rätsel bleibt es still.
const Set<String> ganzStill = {'zartbitter_09'};

/// Die Stücke nach allem, was [weiss] kennt; `null` heißt: wie sonst.
List<String>? wendeMusik(String? kapitel, bool Function(String merkmal)? weiss) {
  List<String>? stuecke;
  for (final (merkmal, wahl) in kapitelMusik[kapitel] ?? const <(String?, List<String>)>[]) {
    if (merkmal == null || weiss != null && weiss(merkmal)) stuecke = wahl;
  }
  if (stuecke == null || stuecke.isEmpty || !_handy) return stuecke;
  final da = [for (final s in stuecke) if (!musikNurGross.contains(s)) s];
  return da.isEmpty ? null : da;
}

/// Der Ort nach der letzten Wende, die [weiss] kennt.
String? wendeOrt(String? kapitel, bool Function(String merkmal)? weiss) {
  if (weiss == null) return null;
  String? ort;
  for (final (merkmal, klang) in kapitelWende[kapitel] ?? const <(String, String?)>[]) {
    if (weiss(merkmal)) ort = klang;
  }
  return ort;
}

/// Was ein Möbelstück von sich gibt, wenn man drangeht: Wer am Pfeffersack
/// riecht, muss niesen. Der Schlüssel ist Kapitel und Ding der Karte.
const Map<String, (String, double)> kapitelDinge = {
  'abendfrieden_02/waschbecken_1': ('szene_tropfen', 0.8),
  'abendfrieden_02/rasenmaeher': ('szene_waschbaer', 0.8),
  'abendfrieden_06/heimsofa': ('szene_summt', 0.8),
  'blue_palm_08/limoautomat': ('szene_kuehlschrank', 0.8),
  'blue_palm_08/car_9_19': ('szene_moewe', 0.8),
  'geschichte_08/vales_schrank': ('szene_quietschen', 0.7),
  'geschichte_08/sommerfeld_uhr': ('szene_dreivierteluhr', 0.9),
  'geschichte_09/klavier': ('szene_schiefesc', 0.8),
  'geschichte_12/kommode_kabine': ('szene_hundertschlaf', 0.8),
  'geschichte_14/unter_tuer': ('szene_quietschen', 0.6),
  'geschichte_15/klingelkiste': ('szene_dreiklingeln', 0.9),
  'geschichte_16/pfeffer': ('szene_pfeffer', 1),
  'geschichte_17/pumpe': ('szene_quietschen', 0.7),
  'geschichte_17/tor_13': ('szene_gartentor', 0.8),
  'geschichte_18/torofen': ('szene_dohle', 0.8),
  'geschichte_18/ruestung': ('szene_ritterhand', 0.8),
  'geschichte_18/kleine_tuer': ('szene_tuersog', 0.8),
  'geschichte_18/alte_lore': ('szene_quietschen', 0.5),
  'geschichte_18/hofstuhl_3': ('szene_zettelwind', 0.7),
  'geschichte_19/faecher_3': ('szene_spind', 0.8),
  'geschichte_19/kassentresor': ('szene_truheraeder', 0.7),
  'geschichte_19/eistruhe': ('szene_wespe', 0.7),
  'geschichte_19/altkisten': ('szene_kassenstempel', 0.5),
  'geschichte_20/tassenbord_schiff': ('szene_zweitassen', 0.8),
  'geschichte_20/bordfunk': ('szene_funk', 0.5),
  'geschichte_20/kissenkiste': ('szene_deckeaus', 0.5),
  'geschichte_20/maschinenwerkbank': ('szene_dosen', 0.6),
  'geschichte_21/schuelerkartei': ('szene_karteischub', 0.8),
  'geschichte_21/pokale': ('szene_pokalwackelt', 0.6),
  'geschichte_21/skelett': ('szene_skelett', 0.6),
  'geschichte_21/mensakuehl': ('szene_kuehlschrank', 0.7),
  'geschichte_21/ballwagen': ('szene_brotspringt', 0.8),
  'geschichte_21/schluesselbrett_s': ('szene_schluessel', 0.6),
  'geschichte_21/globus': ('szene_globusdreht', 0.7),
  'geschichte_22/eimer_halle_2': ('szene_plitsch', 0.9),
  'geschichte_22/eimer_vier_1': ('szene_plitschzwei', 0.9),
  'geschichte_22/garderobe': ('szene_schirm', 0.6),
  'geschichte_22/halle_bank': ('szene_bankknarrt', 0.7),
  'geschichte_22/uhr_5': ('szene_rathaustickt', 0.6),
  'geschichte_22/direktionsakten': ('szene_karteischub', 0.7),
  'geschichte_22/direktionsfarn': ('szene_blattwandert', 0.7),
  'geschichte_22/auktionswagen': ('szene_staubfinger', 0.8),
  'geschichte_22/laubhaufen': ('szene_igelschlaf', 0.8),
  'geschichte_22/kochplatte': ('szene_kessel', 0.5),
  'geschichte_22/schnittchen': ('szene_brotpapier', 0.6),
  'geschichte_23/rohrgang_tuer': ('szene_rohratmet', 0.7),
  'geschichte_23/fahrstuhl': ('szene_ping', 0.6),
  'geschichte_23/teewagen': ('szene_tassefern', 0.6),
  'geschichte_23/waeschewagen': ('szene_waeschewagen', 0.6),
  'geschichte_23/gehstoecke': ('szene_besenstiel', 0.6),
  'geschichte_23/garderobe_haus': ('szene_papierrutscht', 0.5),
  'geschichte_23/briefkaesten_haus': ('szene_briefschlitz', 0.6),
  'geschichte_23/werkzeug_stadt': ('szene_schraubenschluessel', 0.6),
  'geschichte_23/kuehlschrank': ('szene_kuehlschrank', 0.5),
  'geschichte_23/aquarium_vitrine': ('szene_aquariumfern', 0.6),
  'geschichte_23/spieleregal': ('szene_becherkippt', 0.5),
  'geschichte_23/zitronenbaum': ('szene_pingpong', 0.6),
  'geschichte_23/vogelhaus_bienenkasten': ('szene_fluegel', 0.5),
  'geschichte_23/streukiste': ('szene_schaufel', 0.5),
  'geschichte_23/liegestuhl_1': ('szene_dachschnee', 0.5),
  'geschichte_23/radio_hedda': ('szene_zimmerradio', 0.6),
  'geschichte_23/baender': ('szene_rueckspulen', 0.5),
  'geschichte_23/fundsachen_1': ('szene_trillerpfeife', 0.4),
  'geschichte_24/hallenkoffer': ('szene_rucksackwecker', 0.7),
  'geschichte_24/schliess_1': ('szene_rollschuhzwei', 0.7),
  'geschichte_24/kaimuell': ('szene_briefanfaenge', 0.7),
  'geschichte_24/kaibaum': ('szene_kaibaum', 0.6),
  'geschichte_24/kailieferwagen': ('szene_fischeis', 0.6),
  'geschichte_24/zolltresor': ('szene_tresorleer', 0.6),
  'geschichte_24/fahnenschrank': ('szene_fahnenfach', 0.6),
  'geschichte_24/beschlagnahmt_2': ('szene_trompete', 0.4),
  'geschichte_24/stiefelregal': ('szene_gummistiefel', 0.6),
  'geschichte_24/postkarten': ('szene_kartenstaender', 0.6),
  'geschichte_24/budeneis': ('szene_zettelwind', 0.6),
  'geschichte_24/farbregal': ('szene_dosendeckel', 0.5),
  'geschichte_24/steuerrad': ('szene_steuerrad', 0.6),
  'geschichte_24/maschinenklappe': ('szene_dreimal', 0.5),
  'geschichte_24/pfeffer': ('szene_pfeffer', 1),
  'geschichte_24/deckswinde': ('szene_deckswinde', 0.6),
  'geschichte_24/kisten_deck_1': ('szene_tiefesc', 0.7),
  'geschichte_24/schiffsglocke_deck': ('szene_glockeesperanza', 0.6),
  'geschichte_24/steuerhaus': ('szene_vertragdurch', 0.6),
  'nachtexpress_09/tuer_laden': ('szene_ladentuer', 0.8),
  'nachtexpress_09/tuer_archiv': ('szene_quietschen', 0.7),
  'sendeschluss_09/lampe_haft': ('szene_lichtaus', 0.6),
  'siegel_09/tuer_gitter': ('szene_gesang_hoch', 0.7),
};

/// Lässt das Ding [ding] der Karte klingen, sobald sein Text zum ersten Mal kommt.
void dingKlingt(String kapitel, String ding) {
  if (kapitelDinge['$kapitel/$ding'] case (final klang, final laut)) {
    Klang.instanz.einmal(klang, laut: laut);
  }
}

/// Geräte auf der Karte, die in einem Kapitel anders laufen als am Spieleabend:
/// Merkmal (`null` gilt von Anfang an, `a+b` erst mit beiden) und was dann aus
/// Gestalt oder Raum klingt, siehe [Klangquellen.geraete]. Spätere Einträge gehen vor.
const Map<String, List<(String?, Map<String, String?>)>> kapitelGeraete = {
  'siegel_01': [
    ('ereignis:e_sturm', {'grammophon': 'quelle_grammophon', 'generatorzelt': 'quelle_kurbel'}),
  ],
  // Sand in der Leitung: Bis Yusuf ihn repariert hat, steht der Motor.
  'siegel_02': [(null, {'generatorzelt': null})],
  // Wer nachts davor horcht, hört den Eisschrank statt des Motors.
  'siegel_03': [(null, {'generatorzelt': 'quelle_kuehlung'})],
  'siegel_04': [(null, {'generatorzelt': null})],
  'siegel_05': [(null, {'generatorzelt': null})],
  // Der Sturm wird nachgestellt, mit Kurbel und Platte.
  'siegel_06': [
    ('ereignis:e_sturm2', {'grammophon': 'quelle_grammophon'}),
    ('ereignis:e_wind', {'generatorzelt': 'quelle_kurbel'}),
    ('ereignis:e_ruhe', {'grammophon': null, 'generatorzelt': 'quelle_generator'}),
    ('ereignis:e_guten_morgen', {'grammophon': 'quelle_grammophon'}),
  ],
  'siegel_07': [(null, {'generatorzelt': null})],
  'siegel_08': [(null, {'generatorzelt': null})],
  // Ruby spielt den ganzen Abend, bis Lindqvist sie sprechen will.
  'nachtexpress_01': [
    ('ereignis:e_hut', {'salon': 'quelle_klavier'}),
    ('ne_einschreiben+ne_uhr+ne_schritte', {'salon': null}),
  ],
  // Seit der Nacht spielt sie nur noch tief und langsam. Am Abend sitzen alle beim Essen.
  'nachtexpress_03': [
    (null, {'salon': 'quelle_klaviertief'}),
    ('ereignis:e_abend', {'salon': null}),
  ],
  // Es tickt aus einem Postsack, durch den ganzen Wagen.
  'nachtexpress_04': [(null, {'post': 'quelle_taschenuhren'})],
  // So laut war es in der Tatnacht nicht. Da war es still.
  'nachtexpress_06': [
    ('ereignis:e_ruck', {'salon': 'quelle_klavierdunkel'}),
    ('ereignis:e_licht', {'salon': null}),
  ],
  // Fünf Geständnisse. Greta tippt sie ab, bis Ruby aufwacht.
  'nachtexpress_07': [
    (null, {'dining': 'quelle_tippen'}),
    ('ereignis:e_sechs', {'dining': null}),
  ],
  // Hinten im Archiv schreibt jemand, bis man laut vorliest, was fehlt.
  'nachtexpress_09': [
    (null, {'archiv_paris': 'quelle_tippen'}),
    ('ereignis:e_tuer', {'archiv_paris': null}),
  ],
  // Hinter der Tür „Nicht fragen“ summt etwas, und es ist nicht der Strom. In der
  // Küche redet jemand mit einem Kontrabass, und der Kontrabass antwortet.
  'geschichte_06': [
    (null, {'seilrad': 'quelle_seilrad', 'basskasten': 'quelle_gans', 'clock': 'quelle_bahnhofsuhr'}),
    ('verhoer:v_zirngibl', {'basskasten': null}),
    ('ereignis:mitternacht6', {'seilrad': null}),
  ],
  // Das halbe Theater redet im Foyer, Pia näht, und die Standuhr hustet nur noch.
  // Seit der Vorhang unten ist, klopft unter der Bühne jemand an ein Rohr, bis
  // man sie gefunden hat. Nach dem Donner tutet irgendwo ein Hörer, der hängt.
  'geschichte_07': [
    (null, {'foyer': 'quelle_foyer', 'fundus': 'quelle_naehmaschine', 'lichtraum': 'quelle_lichtpult', 'clock': 'quelle_huestuhr', 'telefonzelle': null, 'stove': null}),
    ('ereignis:karte7', {'unterbuehne': 'quelle_rohrklopfen'}),
    ('thema:marlies_weg7', {'unterbuehne': null}),
    ('thema:marlies_wie7', {'unterbuehne': null}),
    ('thema:marlies_zwei7', {'unterbuehne': null}),
    ('thema:marlies_wer7', {'unterbuehne': null}),
    ('ereignis:akt2', {'foyer': null, 'fundus': null}),
    ('ereignis:donner7', {'telefonzelle': 'quelle_hoererpendelt'}),
    ('griff:hoerer7.hoeren8', {'telefonzelle': null}),
    ('raetsel:r_finger7', {'telefonzelle': null}),
  ],
  // Fünf Wohnungen, und jeder redet mit etwas, das nicht antwortet. Wer am
  // Fahrstuhl horcht, hört sie alle ([Klangquellen.imSchacht]) und einen, der
  // viel zu nah ist. Wer dazukommt, ist oben nicht mehr zu hören. Am Ende
  // singt das ganze Haus, und danach fährt der Fahrstuhl, sehr oft hintereinander.
  'geschichte_08': [
    (null, {'petersen': 'quelle_bleche', 'sommerfeld': 'quelle_viertakt', 'yilmaz': 'quelle_schluesselbein', 'milo': 'quelle_radiokind', 'fahrstuhl': 'quelle_brummer', 'kueche': 'quelle_summen'}),
    ('ereignis:sechs8', {'kueche': null}),
    ('ereignis:muetze8', {'fahrstuhl': null}),
    ('ereignis:gewendet8', {'kueche': 'quelle_summen'}),
    ('ereignis:petersen_kommt8', {'petersen': null}),
    ('ereignis:sommerfeld_kommt8', {'sommerfeld': null}),
    ('ereignis:hoftor8', {'yilmaz': null}),
    ('ereignis:milo_kommt8', {'milo': null}),
    ('ereignis:suppe8', {'kueche': null, 'buero': 'quelle_loeffel'}),
    ('ereignis:bescherung8', {'buero': 'quelle_hauskonzert'}),
    ('ereignis:tamme8', {'buero': 'quelle_loeffel'}),
    ('ereignis:live8', {'buero': null}),
    ('ereignis:mitternacht8', {'fahrstuhl': 'quelle_fahrstuhl'}),
  ],
  // In Heddas Zimmer flüstert das Radio, und niemand hört zu. Im Tagesraum
  // schlägt Herr Habicht einzelne Töne an, bis man ihn fragt, warum. Im Keller
  // atmen die vier Rohre: Wer horcht, hört das ganze Haus.
  'geschichte_09': [
    (null, {'radiokommode': 'quelle_marcyszimmer', 'piano': 'quelle_einzeltoene', 'keller': 'quelle_rohrwand'}),
    ('ereignis:kommt9', {'radiokommode': null}),
    ('verhoer:v_habicht9', {'piano': null}),
  ],
  // Das Rad dreht sich weiter, auch wenn die Gondel steht. Dann ist der Strom
  // weg, und danach hält ein Aggregat das ganze Haus im Gespräch. Am Abend
  // drückt Herr Habicht Tasten, bis Frau Sommerfeld sich danebensetzt, und im
  // Schreibzimmer tippen zwei, die es seit fünfundsechzig Jahren nicht mehr getan haben.
  'geschichte_10': [
    (null, {'generator': null, 'vermittlung': null, 'tv': null}),
    ('raetsel:r_leitungen10', {'vermittlung': 'quelle_vermittlung'}),
    ('ereignis:dunkel10', {'seilrad': null, 'sicherungskasten': null, 'vermittlung': null}),
    ('ereignis:licht10', {'seilrad': 'quelle_seilrad', 'sicherungskasten': 'quelle_brummen', 'generator': 'quelle_notstrom', 'vermittlung': 'quelle_vermittlung'}),
    ('ereignis:abend10', {'piano': 'quelle_einzeltoene'}),
    ('thema:sommerfeld_klavier_s10', {'piano': 'quelle_viertakt'}),
    ('ereignis:begegnung10', {'schreibzimmer': 'quelle_rositippt'}),
    ('ereignis:zwoelf10', {'schreibzimmer': null}),
    ('ereignis:hundert10', {'piano': null}),
  ],
  // Das Seil summt genau so lange, bis Marcy nachdenken will.
  'geschichte_11': [
    (null, {'generator': 'quelle_notstrom', 'vermittlung': 'quelle_vermittlung', 'tv': null, 'seilrad': null}),
    ('ereignis:weg11', {'seilrad': 'quelle_seilrad'}),
    ('ereignis:haelt11', {'seilrad': null}),
    ('ereignis:hauruck11', {'piano': 'quelle_viertakt'}),
    ('ereignis:ankunft11', {'piano': null}),
  ],
  // In der Kabine läuft das kleine Radio. Es spielt, wie hundert Leute schlafen.
  'geschichte_12': [
    (null, {'generator': 'quelle_notstrom', 'vermittlung': 'quelle_vermittlung', 'seilrad': null}),
    ('ereignis:muede12', {'radiokommode': 'quelle_schlafradio', 'tv': null}),
    ('griff:hebel12.auf12', {'seilrad': 'quelle_seilrad'}),
    ('ereignis:rojda_da12', {'seilrad': null}),
    ('ereignis:morgen12', {'vermittlung': null}),
  ],
  // In der Eingangshalle tippt eine Dame, bis es halb vier schlägt. Draußen
  // summt die Seilbahn, bis sie vereist.
  'sendeschluss_01': [
    (null, {'eingangshalle': 'quelle_tippen', 'innenhof': 'quelle_seilrad', 'tonkabine': 'quelle_band'}),
    ('ereignis:e_dame_geht', {'eingangshalle': null}),
    ('ereignis:e_umschlag', {'innenhof': null}),
  ],
  // „Einer der Schwäne ist dicker als die anderen. Außerdem summt er.“
  'sendeschluss_03': [
    (null, {'kantine': 'quelle_brummen', 'tonkabine': 'quelle_band'}),
    ('raetsel:r_schwan', {'kantine': null}),
  ],
  // Die sehr helle Lampe im Besuchszimmer summt, bis man sie nach Paragraf siebzehn löscht.
  'sendeschluss_09': [
    (null, {'besuch_haft': 'quelle_neon', 'telefonzelle': null}),
    ('m_lampe9', {'besuch_haft': null}),
  ],
  // Dreimal dasselbe Lied, dann zieht Sol den Stecker.
  'blue_palm_01': [('ereignis:e_dreimal', {'jukebox': null})],
  'blue_palm_02': [(null, {'jukebox': null})],
  // Der Strom ist weg. Danach läuft draußen Helena, und zwar für alle hörbar.
  'blue_palm_03': [
    (null, {'jukebox': null}),
    ('ereignis:e_dunkel', {'trockner': null, 'waschmaschine': null, 'neon_sign': null, 'telefonzelle': null, 'fridge': null}),
    ('ereignis:e_container', {'parking': 'quelle_generator', 'fridge': 'quelle_kuehlung'}),
  ],
  'blue_palm_04': _notstrom,
  'blue_palm_05': _notstrom,
  'blue_palm_06': _notstrom,
  'blue_palm_07': _notstrom,
  // Um sieben ist Helena müde, und keiner braucht sie mehr.
  'blue_palm_08': [
    ..._notstrom,
    ('ereignis:e_sieben', {'parking': null}),
  ],
  // Frieda kommt mit laufendem Motor zurück. Zum Frühstück stellt Hein ihn ab.
  'geschichte_16': [('ereignis:buch16', {'barkasse': null})],
  // Für einen, der alles hört, geht eine Maschine nach der anderen aus. Nach dem
  // Pfiff läuft alles wieder, und der Verstärker spielt das Lied vom Sommer.
  'geschichte_19': [
    ('m_pumpen19', {'pumpenkeller': null}),
    ('m_trockner19', {'umkleiden': null}),
    ('m_fritteuse19', {'kiosk': null}),
    ('ereignis:sprung19', {'pumpenkeller': 'quelle_pumpen', 'umkleiden': 'quelle_haartrockner', 'kiosk': 'quelle_verstaerker'}),
    ('ereignis:abend19', {'umkleiden': null, 'kiosk': null}),
  ],
  // Herr Müller ist ein Schiffsdiesel und geht um Viertel nach zehn aus. Am Morgen
  // springt er an, als wäre nichts gewesen. Die fünf Herren summen, bis es hell wird.
  'geschichte_20': [
    ('ereignis:minute20', {'schiff_maschine': null}),
    ('ereignis:morgen20', {'schiff_maschine': 'quelle_mueller', 'schiff_vordeck': null}),
    ('ereignis:steg20', {'schiff_maschine': null}),
  ],
  // Die Kugeln klicken nur, solange Herr Kessler davorsteht. Mit dem Gong ist der Hof
  // leer, und abends ruhen auch Kopierer, Gulasch und Leim. Das Dach steht offen.
  'geschichte_21': [
    (null, {'physiksaal': null}),
    ('ereignis:dritte21', {'physiksaal': 'quelle_kugelstoss'}),
    ('ereignis:walter21', {'physiksaal': null, 'werkstatt': null}),
    ('ereignis:tuer21', {'schulhof': null}),
    ('ereignis:nacht21', {'lehrerzimmer': null, 'mensa': null, 'klang/sternwarte': 'atmo_sternnacht'}),
  ],
  // Neun Eimer haben neun Töne, und die Direktorin unterschreibt. Um Viertel nach fünf fehlt
  // zwischen vierzig Uhren eine, bis man ihr den Deckel aus dem Kasten nimmt.
  'geschichte_22': [
    (null, {'halle': 'quelle_neuneimer', 'direktion': 'quelle_fuellfeder', 'wache': 'quelle_band', 'klang/lieferhof': 'atmo_herbsthof'}),
    ('ereignis:uhr22', {'uhren': 'quelle_neununddreissig'}),
    ('f_deckel22', {'uhren': 'quelle_uhren'}),
    ('ereignis:auktion22', {'direktion': null, 'klang/saal_vier': 'atmo_saalstill'}),
  ],
  // Die Standuhr geht elf Minuten nach. Sobald man weiß, dass die Rohre atmen, hört man es auch
  // hinter dem Klavier, bis neun Leute es zur Seite schieben. In Zimmer neun tropft es.
  'geschichte_23': [
    (null, {'standuhr_tag': 'quelle_lahmuhr', 'fernseher': null, 'hebelbank_rohrpost': 'quelle_rohrwand', 'flurpflanze': 'quelle_zimmerneun'}),
    ('ereignis:gang23', {'klavier': 'quelle_rohratem'}),
    ('ereignis:schieben23', {'klavier': null}),
  ],
  // Die „Frieda“ ist zugedeckt, bis Tjark dreimal klopft. Oben auf dem Speicher schlafen achtundzwanzig
  // Kinder und Herr Immel, am Ponton klingelt das Eis, und auf dem Strom läuft eine sehr große Maschine.
  'geschichte_24': [
    (null, {'barkasse': null, 'ponton': 'quelle_eisketten'}),
    ('ereignis:einwurf24', {'speicherboden': 'quelle_schlaflager', 'fischbude': null, 'klang/speicherboden': 'atmo_speichernacht'}),
    ('ereignis:barfuss24', {'speicherboden': null}),
    ('ereignis:aufbruch24', {'fischbude': 'quelle_bratpfanne', 'klang/speicherboden': 'atmo_depot'}),
    ('ereignis:schiff24', {'barkasse': 'quelle_barkasse', 'frachtschiff': 'quelle_frachter', 'klang/barkasse': 'atmo_laengsseits'}),
    ('ereignis:zurueck24', {'barkasse': null, 'frachtschiff': null, 'klang/barkasse': 'atmo_unterdeck'}),
  ],
  // Um neun hält Valentin die Bänder an. Nachts läuft nur, was von allein läuft, und am sechsten Januar nichts mehr.
  'zartbitter_02': _feierabend,
  'zartbitter_03': _feierabend,
  'zartbitter_04': _feierabend,
  'zartbitter_05': _feierabend,
  'zartbitter_06': _feierabend,
  'zartbitter_07': _feierabend,
  'zartbitter_08': _feierabend,
  'zartbitter_09': [
    (null, {'schoko_kessel': null, 'schoko_laufband': null, 'schoko_walzwerk': null, 'schoko_druck': null, 'schoko_brunnen': null}),
    // Es klopft wieder, und der große Kessel dreht sich. Die Bänder bleiben stehen: Es ist Feiertag.
    ('ereignis:e_klonk', {'schoko_kessel': 'quelle_schokokessel', 'schoko_druck': 'quelle_druckmesser', 'schoko_brunnen': 'quelle_schokobrunnen'}),
  ],
};

/// Die Schokoladenfabrik nach der Arbeit: Die Bänder und das Walzwerk stehen.
const _feierabend = <(String?, Map<String, String?>)>[
  (null, {'schoko_laufband': null, 'schoko_walzwerk': null}),
];

/// Das Motel ohne Leitung: Musik, Wäsche und Schild stehen still, draußen läuft Helena.
const _notstrom = <(String?, Map<String, String?>)>[
  (null, {'jukebox': null, 'waschmaschine': null, 'neon_sign': null, 'telefonzelle': null, 'parking': 'quelle_generator'}),
];

/// Was nach allem, was [weiss] kennt, in [kapitel] anders läuft.
Map<String, String?> geraeteStand(String? kapitel, bool Function(String merkmal)? weiss) => {
      for (final (merkmal, geraete) in kapitelGeraete[kapitel] ?? const <(String?, Map<String, String?>)>[])
        if (merkmal == null || weiss != null && merkmal.split('+').every(weiss)) ...geraete,
    };

/// Akten, deren Kapitel meistens anders klingen als ihr Abend.
const Map<String, String> kapitelGrund = {'nachtexpress': 'atmo_schneezug'};

/// Wie es bei Tag klingt (`zeit: tag` im Kapitel), wo die Nacht etwas anderes
/// erzählt: Auf der Grabung wird gearbeitet, am Pool lachen die Möwen.
const Map<String, String> tagOrt = {'siegel': 'atmo_grabung', 'blue_palm': 'atmo_pool', 'abendfrieden': 'atmo_sonntag', 'maskenball': 'atmo_kanaltag'};

/// Orte mit eigener Karte, die zu keiner Akte allein gehören
/// (`content/ermittlung/orte`), und wie es dort klingt.
const Map<String, String> schauplatz = {
  'gefaengnis': 'atmo_gefaengnis',
  'gefaengnis_heute': 'atmo_gefaengnis',
  'gefaengnis_kairo': 'atmo_kairo',
  'garten_winter': 'atmo_schnee',
  'museum': 'atmo_museum',
  'paris': 'atmo_paris',
  'bahnhof': 'atmo_bahnhof',
  'tauwetter': 'atmo_tauwetter',
  'haus': 'atmo_haus',
  'hanghaus': 'atmo_hanghaus',
  'theater': 'atmo_saal',
  'silvester': 'atmo_tannenhoehe',
  'brueckenstrasse': 'atmo_brueckenstrasse',
  'hafen': 'atmo_hafen',
  'kleingarten': 'atmo_sonntag',
  'burg_juni': 'atmo_burgjuni',
  'freibad': 'atmo_freibad',
  'see': 'atmo_see',
  'schule': 'atmo_schule',
  'museum_herbst': 'atmo_museumtag',
  'hanghaus_martin': 'atmo_martinshaus',
  'hafen_winter': 'atmo_hafenwinter',
};

/// Kapitel, zu deren Filmplakat ein eigenes Stück läuft. In Blue Palm singen am Ende
/// alle das Lied zu Ende, um das es neun Kapitel lang ging.
const Map<String, String> kapitelAbspann = {'geschichte_06': 'bahnhof', 'geschichte_07': 'kammerspiele', 'geschichte_08': 'einer_mehr', 'geschichte_09': 'donnerstag', 'geschichte_10': 'hundert_stuehle', 'geschichte_11': 'live', 'geschichte_12': 'ganz', 'geschichte_13': 'zwei_stuehle', 'geschichte_14': 'bis_mitternacht', 'geschichte_15': 'tauwetter', 'geschichte_16': 'atempause', 'geschichte_17': 'haltestellen', 'geschichte_18': 'glueck_auf', 'geschichte_19': 'von_hier', 'geschichte_20': 'letzter_halt', 'geschichte_21': 'da_ist_er', 'geschichte_22': 'alle_zehn', 'geschichte_23': 'angekommen', 'geschichte_24': 'zwoelf_karten', 'nachtexpress_09': 'paris', 'blue_palm_09': 'frag_mich_nicht', 'zartbitter_09': 'zart_stunde'};

/// Vor Gericht: Durchs Fenster kommt je Saal etwas anderes (`Saalart`), und die zweite Spur zählt,
/// wie viele Stühle noch leer sind.
Klangbild gerichtKlang(String saal, double druck) => Klangbild(
  musik: 'spiel_gericht',
  zweispurig: true,
  pegel: 0.6,
  spannung: 0.8 * druck,
  atmosphaere: const {'ventilator': 'atmo_kairo', 'regen': 'atmo_regen', 'studio': 'atmo_studio', 'palme': 'atmo_pool', 'eisblumen': 'atmo_tauwetter', 'lichter': 'atmo_keller', 'eichentuer': 'atmo_burgjuni', 'russfenster': 'atmo_russfenster'}[saal] ?? 'atmo_saalstill',
  ortGilt: true,
  pausen: true,
  wechsel: const ['raetsel_3'],
);

/// „Dein Büro“: Die zweite Spur sind die Leute. [fuelle] (0..1) sagt, wie viele von ihnen mitspielen.
Klangbild bueroKlang(Kapitelszene s, double fuelle, {required bool tag}) => Klangbild(
  musik: 'spiel_buero',
  zweispurig: true,
  pegel: s == Kapitelszene.gespraech ? 0.45 : 0.75,
  spannung: 0.9 * fuelle,
  atmosphaere: 'atmo_buero',
  pausen: true,
  wechsel: tag ? const ['detektei_spur', 'detektei'] : const ['detektei_abend', 'detektei_spur'],
);

/// Musik und Atmosphäre für die Szene [s] in einem Kapitel der Akte [akte].
/// [druck] (0..1) zählt im Verhör, im Finale und beim Erkunden, dort steht er
/// für den Ernst der Lage. Kapitel ohne Akte (Prolog, Archiv) nennen `null`.
/// [kapitel] (`ravensmoor_03`) nennt den Ort genauer, siehe [kapitelOrt], und
/// [tag] die Tageszeit, siehe [tagOrt]. [wende] geht allem vor, siehe [kapitelWende].
/// [verhoer] nennt das Verhör, wenn ein Kapitel mehrere hat, in der Altstadt das Spiel, an dem man sitzt.
/// [stuecke] sind eigene Stücke zum Umsehen, siehe [kapitelMusik].
///
/// Spielt ein Kapitel an einem eigenen Schauplatz (`gefaengnis`), bleibt die
/// Musik bei der Akte, zu der es gehört.
///
/// `altstadt` und `beschattung` sind keine Akten: Dort steht in [kapitel] die
/// Lage der Stadt, siehe [Stadtklang.lage].
Klangbild kapitelKlang(String? akte, Kapitelszene s, {String? kapitel, double druck = 0, bool tag = false, String? wende, List<String>? stuecke, String? verhoer}) {
  if (akte == 'altstadt') return verhoer == 'boule' ? Stadtklang.boule(kapitel, druck) : Stadtklang.bild(kapitel, s);
  if (akte == 'buero') return bueroKlang(s, druck, tag: tag);
  if (akte == 'beschattung' && s == Kapitelszene.schleichen) return Stadtklang.folgen(kapitel, druck);
  final reihe = kapitel?.replaceFirst(RegExp(r'_\d+$'), '');
  final genau = wende ?? kapitelOrt[kapitel] ?? schauplatz[akte] ?? (tag ? tagOrt[akte] : null) ?? kapitelGrund[akte];
  final hier = _handy ? null : ortMusik[akte];
  if (!akteKlang.containsKey(akte) && akteKlang.containsKey(reihe)) akte = reihe;
  final eigen = akteKlang[akte];
  final ort = genau ?? eigen?.atmosphaere ?? 'atmo_buero', gilt = genau != null;
  final eigenes = (_handy ? null : kapitelVerhoer['$kapitel/$verhoer'] ?? kapitelVerhoer[kapitel]) ?? _verhoer(akte);
  Klangbild fest(String musik, double pegel, {String? atmosphaere}) => Klangbild(musik: musik, pegel: pegel, atmosphaere: atmosphaere ?? ort, ortGilt: gilt && atmosphaere == null);
  return switch (s) {
    Kapitelszene.erkunden || Kapitelszene.gespraech when ohneMusik.contains(ort) => Klangbild(musik: null, atmosphaere: ort, ortGilt: true),
    Kapitelszene.titel || Kapitelszene.gespraech || Kapitelszene.verhoer || Kapitelszene.raetsel when ganzStill.contains(kapitel) && (stuecke?.isEmpty ?? false) =>
      Klangbild(musik: null, atmosphaere: ort, ortGilt: true),
    Kapitelszene.titel => fest('geschichte', 0.85),
    Kapitelszene.erkunden when stuecke != null => stuecke.isEmpty
        ? Klangbild(musik: null, atmosphaere: ort, ortGilt: true)
        : Klangbild(musik: stuecke.first, zweispurig: musikZweispurig.contains(stuecke.first), pegel: 0.75, spannung: 0.6 * druck, atmosphaere: ort, ortGilt: gilt, pausen: true, wechsel: stuecke.sublist(1)),
    Kapitelszene.erkunden => eigen == null
        ? Klangbild(musik: hier ?? 'detektei', pegel: 0.75, atmosphaere: ort, ortGilt: gilt, pausen: true, wechsel: ['detektei_abend', hier ?? 'detektei_spur', if (hier != null) 'detektei_spur'])
        : hier != null
            ? Klangbild(musik: hier, pegel: 0.75, atmosphaere: ort, ortGilt: gilt, pausen: true, wechsel: ['${akte}_ruhig', hier])
            : Klangbild(musik: akte, zweispurig: true, pegel: 0.75, spannung: 0.6 * druck, atmosphaere: ort, ortGilt: gilt, pausen: true, wechsel: ['${akte}_ruhig', '${akte}_spur', if (!_handy) '${akte}_nacht']),
    Kapitelszene.gespraech => fest(eigen == null ? 'archiv' : '${akte}_ruhig', 0.6),
    Kapitelszene.verhoer when verhoerStumm.contains('$kapitel/$verhoer') => Klangbild(musik: null, atmosphaere: ort, ortGilt: true),
    Kapitelszene.verhoer => Klangbild(musik: eigenes, zweispurig: true, pegel: verhoerPegel['$kapitel/$eigenes'] ?? verhoerPegel[eigenes] ?? 0.75, spannung: druck, atmosphaere: ort, ortGilt: gilt),
    Kapitelszene.raetsel => Klangbild(musik: 'raetsel', pegel: 0.65, atmosphaere: ort, ortGilt: gilt, pausen: true, wechsel: const ['raetsel_2', 'raetsel_3'], reihum: true),
    Kapitelszene.archiv => fest('archiv', 0.7, atmosphaere: 'atmo_buero'),
    Kapitelszene.nachtradio => const Klangbild(musik: 'nachtradio', pegel: 0.6, atmosphaere: null),
    Kapitelszene.kontor => fest('kontor', 0.75),
    Kapitelszene.anklage => fest('anklage', 0.9),
    Kapitelszene.tat => fest('finale', 0.8),
    Kapitelszene.gestaendnis => fest('gestaendnis', 0.75),
    Kapitelszene.abspann => fest((_handy ? null : kapitelAbspann[kapitel]) ?? 'aufloesung', 0.8),
    Kapitelszene.live => Klangbild(musik: 'live', zweispurig: true, pegel: 0.75, spannung: druck, atmosphaere: null),
    Kapitelszene.schleichen => Klangbild(musik: _schleichen(akte), zweispurig: true, pegel: 0.65, spannung: druck, atmosphaere: ort, ortGilt: gilt),
    Kapitelszene.ohneSchnitt => Klangbild(musik: 'ohne_schnitt', zweispurig: true, pegel: 0.75, spannung: druck, atmosphaere: null),
  };
}

/// Kurze Einsätze der Geschichte. Die Musik weicht zurück und kommt wieder.
abstract final class Kapitelton {
  /// Ein Kapitel schlägt auf.
  static void kapitel() {
    _gefragt = null;
    Klang.instanz.stich('stich_kapitel');
  }

  /// Eine Spur kommt ins Notizbuch.
  static void fund() => Klang.instanz.stich('stich_fund', laut: 0.7, weichen: 0.55);

  /// Im Verhör platzt eine Lüge.
  static void treffer() => Klang.instanz.stich('stich_treffer', laut: 0.9);

  /// Der Beleg passt nicht, oder der Bericht stimmt noch nicht.
  static void daneben() => Klang.instanz.stich('stich_daneben', laut: 0.8, weichen: 0.35);

  /// Die Geduld ist aufgebraucht, das Verhör bricht ab.
  static void abbruch() => Klang.instanz.stich('stich_abbruch', laut: 0.9);

  /// Eine Entscheidung steht an. Klingt je [frage] nur einmal, auch wenn das
  /// Fenster noch einmal aufgeht.
  static void wahl(String frage) {
    if (_gefragt == frage) return;
    _gefragt = frage;
    Klang.instanz.stich('stich_wahl', laut: 0.85, weichen: 0.3);
  }

  static String? _gefragt;

  /// Es wird Tag, oder es wird Nacht.
  static void zeit() => Klang.instanz.stich('stich_zeit', laut: 0.85);

  /// Der Bericht stimmt.
  static void bericht() => Klang.instanz.stich('stich_bericht');

  /// Die Sterne am Ende, 0 bis 3, im Takt des Bildes.
  static void sterne(int zahl) => Klang.instanz.stich('stich_sterne${zahl.clamp(0, 3)}');

  /// Womit sich [person] verrät, wenn ein Satz nicht stimmt. Jede Figur hat
  /// ihr eigenes Geräusch und behält es: Wer hinhört, kennt es bald.
  static void regung(String person) => Klang.instanz.spiele(regungVon(person), streuung: 0.02);

  /// Ein Schattenriss liegt da.
  static void riss() => Klang.instanz.stich('stich_riss');

  /// Die andere Hälfte eines Blatts ist gefunden.
  static void haelfte() => Klang.instanz.stich('stich_haelfte');

  /// Das Nachtradio meldet sich. Vor der Folge zur [akte] (1 bis 8, in der
  /// Reihenfolge der Geschichte) fehlt der Ton Nummer [akte], so wie in der
  /// Sendung jedes Mal eine Sache fehlt. Ohne [akte] sind alle acht da.
  static void nachtradio([int? akte]) => Klang.instanz.stich('stich_radio${akte ?? ''}', weichen: 0);
}

/// Regungen, die zur Figur passen. Wer hier fehlt, bekommt eine zugeteilt.
const Map<String, String> regungen = {
  // Geschichte
  'sommerfeld': 'regung_glas', 'marlies': 'regung_ring', 'nachtweih': 'regung_stoff', 'enzo': 'regung_geschirr', 'zirngibl': 'regung_gans',
  // Schlosskeller
  'tim': 'regung_finger', 'can': 'regung_fuss', 'kaan': 'regung_stuhl', 'ahmet': 'regung_glas', 'dilara': 'regung_stoff', 'olli': 'regung_finger', 'emine': 'regung_glas', 'fatma': 'regung_ring', 'ebert': 'regung_stoff',
  // Gewölbe
  'adnan': 'regung_fuss', 'rojda': 'regung_ring', 'jonas': 'regung_stuhl', 'elif': 'regung_finger', 'merle': 'regung_stoff', 'moser': 'regung_finger',
  // Ravensmoor
  'neffe': 'regung_stuhl', 'gaertner': 'regung_fuss', 'witwe': 'regung_glas', 'koechin': 'regung_stoff', 'aerztin': 'regung_glas', 'anwalt': 'regung_finger', 'butler': 'regung_stoff', 'bodkin': 'regung_stuhl',
  // Das rote Siegel
  'morgenroth': 'regung_stuhl', 'yusuf': 'regung_fuss', 'konrad': 'regung_finger', 'nadia': 'regung_glas', 'adelheid': 'regung_ring', 'idris': 'regung_glas', 'clara': 'regung_stoff',
  // Abendfrieden
  'swantje': 'regung_finger', 'walter': 'regung_stuhl', 'hilde': 'regung_stoff', 'ruediger': 'regung_fuss', 'jutta': 'regung_glas',
  // Nachtexpress
  'watchmaker': 'regung_uhr', 'waiter': 'regung_geschirr', 'countess': 'regung_seide', 'secretary': 'regung_taste', 'conductor': 'regung_fuss', 'doctor': 'regung_finger', 'singer': 'regung_ring', 'student': 'regung_stuhl', 'nagl': 'regung_stoff',
  // Sendeschluss: Hedda hört auf zu summen, und Voss stoppt eine Zeit, die niemand läuft.
  'hedda': 'regung_summen', 'voss': 'regung_stoppuhr',
  // Karl dreht die Mütze, Poldi steht im Kies, und Vera stellt den Henkel gerade.
  'karl': 'regung_stoff', 'poldi': 'regung_fuss', 'vera': 'regung_geschirr',
  // Blue Palm: Franks Ring klopft an die Tasse, und Toby hört auf zu wippen.
  'frank': 'regung_ring', 'toby': 'regung_fuss', 'dottie': 'regung_stoff', 'sol': 'regung_glas', 'dale': 'regung_finger', 'viv': 'regung_stuhl',
  // Die Gegenseite. Die Dame im Studio schneidet auch gern Fäden ab.
  'wren': 'regung_schere', 'falk': 'regung_schere',
};

// Uhr, Geschirr, Seide, Schreibmaschine, Schere, Gans, Summen und Stoppuhr gehören fest zu ihrer Figur.
const _regungen = ['regung_stuhl', 'regung_stoff', 'regung_finger', 'regung_ring', 'regung_fuss', 'regung_glas'];

/// Das Geräusch, mit dem sich [person] verrät, immer dasselbe.
String regungVon(String person) => regungen[person] ?? _regungen[person.codeUnits.fold(7, (a, b) => (a * 31 + b) & 0xffff) % _regungen.length];

/// Wie laut und wie schnell das eigene Herz im Verhör und beim Schleichen schlägt; `null` heißt:
/// Noch ist es nicht eng genug.
({double laut, double tonhoehe})? pulsBei(double druck) {
  if (druck < 0.45) return null;
  final x = ((druck - 0.45) / 0.55).clamp(0.0, 1.0);
  return (laut: 0.3 + 0.7 * x, tonhoehe: 0.94 + 0.4 * x);
}

/// Wann die acht Töne des Nachtradios einsetzen, für Lämpchen, die mitleuchten.
const nachtradioToene = [0, 326, 652, 1304, 1957, 2283, 2609, 3261];

/// Lässt die Musik zur [szene] laufen, solange [child] zu sehen ist. Ändern
/// sich Szene oder [druck], wandert die Musik mit. Liegt ein zweites Kapitelton-
/// Feld darüber (etwa ein Rätsel im Kapitel), gibt es sie danach zurück.
class KapitelMusik extends StatefulWidget {
  const KapitelMusik({super.key, required this.akte, required this.szene, this.kapitel, this.tag = false, this.druck = 0, this.tut, this.weiss, this.saal, required this.child});

  final String? akte;
  final Kapitelszene szene;

  /// Kennung des Kapitels (`ravensmoor_03`): Dann klingt auch der Ort danach.
  final String? kapitel;

  /// Ob es gerade Tag ist (`zeit` des Kapitels).
  final bool tag;

  /// Wie eng es wird, 0 bis 1.
  final double druck;

  /// Woran der Spieler gerade sitzt, etwa `verhoer:v_enzo`.
  final String? tut;

  /// Was der Spieler schon erreicht hat, für Orte, die sich unterwegs ändern.
  final bool Function(String merkmal)? weiss;

  /// Vor Gericht: in welchem Saal ([gerichtKlang]).
  final String? saal;
  final Widget child;

  @override
  State<KapitelMusik> createState() => _KapitelMusikState();
}

class _KapitelMusikState extends State<KapitelMusik> {
  /// Alle offenen Felder, das oberste zuletzt.
  static final List<_KapitelMusikState> _offen = [];

  late String? _wende = wendeOrt(widget.kapitel, widget.weiss);
  late List<String>? _stuecke = wendeMusik(widget.kapitel, widget.weiss);

  void _geraeteStellen() => Klangquellen.instanz.geraete = geraeteStand(widget.kapitel, widget.weiss);

  void _stellen() {
    _klangbild();
    // Was zu keinem Fall gehört, gehört zur großen Geschichte.
    Klang.instanz.farbe = Klang.hatFarbe(widget.akte) ? widget.akte : 'geschichte';
  }

  void _klangbild() {
    if (widget.saal case final saal? when widget.szene == Kapitelszene.verhoer) {
      Musikregie.instanz.kapitel(_offen, gerichtKlang(saal, widget.druck.clamp(0.0, 1.0)));
      return _puls(null);
    }
    Musikregie.instanz.kapitel(_offen, kapitelKlang(widget.akte, widget.szene, kapitel: widget.kapitel, tag: widget.tag, wende: _wende, stuecke: _stuecke, verhoer: widget.tut?.split(':').last, druck: widget.druck.clamp(0.0, 1.0)));
    _puls(widget.szene == Kapitelszene.verhoer || widget.szene == Kapitelszene.schleichen ? pulsBei(widget.druck) : null);
  }

  static bool _schlaegt = false;
  static void _puls(({double laut, double tonhoehe})? wie) {
    if (wie == null && !_schlaegt) return;
    _schlaegt = wie != null;
    Klang.instanz.dauertoene({'quelle_puls': ?wie});
  }

  @override
  void initState() {
    super.initState();
    _offen.add(this);
    _geraeteStellen();
    _stellen();
    for (final wo in [widget.akte, if (widget.szene == Kapitelszene.schleichen) 'einsatz', if (widget.kapitel?.contains(RegExp(r'_\d')) ?? false) 'ermittlung']) {
      if (wo != null) Klang.instanz.halteBereit(wo);
    }
  }

  @override
  void didUpdateWidget(KapitelMusik alt) {
    super.didUpdateWidget(alt);
    final vorher = _wende, stuecke = _stuecke;
    _wende = wendeOrt(widget.kapitel, widget.weiss);
    _stuecke = wendeMusik(widget.kapitel, widget.weiss);
    if (identical(_offen.last, this)) _geraeteStellen();
    if (vorher == _wende && listEquals(stuecke, _stuecke) && alt.akte == widget.akte && alt.szene == widget.szene && alt.kapitel == widget.kapitel && alt.tag == widget.tag && alt.druck == widget.druck && alt.tut == widget.tut) return;
    if (identical(_offen.last, this)) _stellen();
  }

  @override
  void dispose() {
    final oben = identical(_offen.last, this);
    _offen.remove(this);
    if (_offen.isEmpty) {
      Musikregie.instanz.verlassen(_offen);
      _puls(null);
      Klangquellen.instanz.geraete = const {};
    } else if (oben) {
      _offen.last._geraeteStellen();
      _offen.last._stellen();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
