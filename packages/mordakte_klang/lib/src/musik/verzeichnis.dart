import '../namen.dart' show butlerGaenge;
import 'partitur.dart';
import 'stuecke/abendfrieden.dart';
import 'stuecke/altstadt.dart';
import 'stuecke/bahnhof.dart';
import 'stuecke/blue_palm.dart';
import 'stuecke/burg.dart';
import 'stuecke/butler.dart';
import 'stuecke/detektei.dart';
import 'stuecke/finale.dart';
import 'stuecke/gipfel.dart';
import 'stuecke/freibad.dart';
import 'stuecke/fruehling.dart';
import 'stuecke/garten.dart';
import 'stuecke/hafen.dart';
import 'stuecke/geschichte.dart';
import 'stuecke/gewoelbe.dart';
import 'stuecke/hang.dart';
import 'stuecke/haus.dart';
import 'stuecke/kapitel.dart';
import 'stuecke/lied.dart';
import 'stuecke/motel.dart';
import 'stuecke/museum.dart';
import 'stuecke/nacht.dart';
import 'stuecke/nachtexpress.dart';
import 'stuecke/fips.dart';
import 'stuecke/nebel.dart';
import 'stuecke/martin.dart';
import 'stuecke/rand.dart';
import 'stuecke/ravensmoor.dart';
import 'stuecke/reise.dart';
import 'stuecke/ruhig.dart';
import 'stuecke/schleichen.dart';
import 'stuecke/schlosskeller.dart';
import 'stuecke/schokolade.dart';
import 'stuecke/schule.dart';
import 'stuecke/see.dart';
import 'stuecke/sendeschluss.dart';
import 'stuecke/siegel.dart';
import 'stuecke/silvester.dart';
import 'stuecke/sendung.dart';
import 'stuecke/spiele.dart';
import 'stuecke/spur.dart';
import 'stuecke/stiche.dart';
import 'stuecke/studio.dart';
import 'stuecke/theater.dart';
import 'stuecke/trailer.dart';
import 'stuecke/winter.dart';
import 'stuecke/maskenball.dart';
import 'stuecke/rueckwaerts.dart';
import 'stuecke/zartbitter.dart';

/// Alle Schleifen (Name → Partitur). Die Dateien heißen `musik_<name>.ogg`,
/// weitere Stämme `musik_<name>_<stamm>.ogg`.
final Map<String, Partitur Function()> musikKatalog = {
  'detektei': detektei,
  'schlosskeller': schlosskeller,
  'gewoelbe': gewoelbe,
  'ravensmoor': ravensmoor,
  'nachtexpress': nachtexpress,
  'blue_palm': bluePalm,
  'sendeschluss': sendeschluss,
  'abendfrieden': abendfrieden,
  'siegel': siegel,
  'zartbitter': zartbitter,
  'maskenball': maskenball,
  'schlosskeller_ruhig': schlosskellerRuhig,
  'gewoelbe_ruhig': gewoelbeRuhig,
  'ravensmoor_ruhig': ravensmoorRuhig,
  'nachtexpress_ruhig': nachtexpressRuhig,
  'blue_palm_ruhig': bluePalmRuhig,
  'sendeschluss_ruhig': sendeschlussRuhig,
  'abendfrieden_ruhig': abendfriedenRuhig,
  'siegel_ruhig': siegelRuhig,
  'zartbitter_ruhig': zartbitterRuhig,
  'maskenball_ruhig': maskenballRuhig,
  // Musik zum Suchen in den langen Kapiteln
  'schlosskeller_spur': schlosskellerSpur,
  'gewoelbe_spur': gewoelbeSpur,
  'ravensmoor_spur': ravensmoorSpur,
  'nachtexpress_spur': nachtexpressSpur,
  'blue_palm_spur': bluePalmSpur,
  'sendeschluss_spur': sendeschlussSpur,
  'abendfrieden_spur': abendfriedenSpur,
  'siegel_spur': siegelSpur,
  'zartbitter_spur': zartbitterSpur,
  'maskenball_spur': maskenballSpur,
  // Die Spielteile außerhalb der Akten
  'spiel_puppenhaus': spielPuppenhaus,
  'spiel_kabinett': spielKabinett,
  'spiel_zeitung': spielZeitung,
  'spiel_alibi': spielAlibi,
  'spiel_augenzeuge': spielAugenzeuge,
  'spiel_wette': spielWette,
  'spiel_bunt': spielBunt,
  'spiel_bunt_ansage': spielBuntAnsage,
  'spiel_bunt_hinten': spielBuntHinten,
  'spiel_sendung': spielSendung,
  'spiel_ohr': spielOhr,
  'spiel_peilwagen': spielPeilwagen,
  'spiel_jagd': spielJagd,
  'spiel_unruh': spielUnruh,
  'spiel_gericht': spielGericht,
  'spiel_buero': spielBuero,
  'spiel_kasse': spielKasse,
  'spiel_geruecht': spielGeruecht,
  'spiel_kino': spielKino,
  'spiel_hotel': spielHotel,
  'spiel_gesucht': spielGesucht,
  'spiel_passagiere': spielPassagiere,
  'spiel_passagiere_abend': spielPassagiereAbend,
  'spiel_maulwurf': spielMaulwurf,
  'spiel_stammrunde': spielStammrunde,
  'spiel_elstern': spielElstern,
  'spiel_elstern_abteil': spielElsternAbteil,
  'spiel_vogelfrei': spielVogelfrei,
  'spiel_wartesaal': spielWartesaal,
  'spiel_friedel': spielFriedel,
  'spiel_rueckwaerts': spielRueckwaerts,
  'spiel_kalender': spielKalender,
  // „Der Butler war’s!“: vier Gänge für den Dienst, einer für danach
  for (var g = 1; g <= butlerGaenge.length; g++) 'spiel_butler_$g': () => butlerDienst(g),
  'spiel_butler': butlerFeierabend,
  'spiel_runde': spielRunde,
  // Vierte Stücke, mit viel Platz dazwischen
  'detektei_abend': detekteiAbend,
  'detektei_spur': detekteiSpur,
  'schlosskeller_nacht': schlosskellerNacht,
  'gewoelbe_nacht': gewoelbeNacht,
  'ravensmoor_nacht': ravensmoorNacht,
  'nachtexpress_nacht': nachtexpressNacht,
  'blue_palm_nacht': bluePalmNacht,
  'sendeschluss_nacht': sendeschlussNacht,
  'abendfrieden_nacht': abendfriedenNacht,
  'siegel_nacht': siegelNacht,
  'zartbitter_nacht': zartbitterNacht,
  'maskenball_nacht': maskenballNacht,
  // Die große Geschichte
  'geschichte': geschichte,
  'geschichte_auftakt': geschichteAuftakt,
  'verhoer': verhoer,
  'verhoer_schloss': verhoerSchloss,
  'verhoer_nacht': verhoerNacht,
  'verhoer_garten': verhoerGarten,
  'verhoer_siegel': verhoerSiegel,
  'verhoer_treppe': verhoerTreppe,
  'verhoer_museum': verhoerMuseum,
  'museum': museum,
  'verhoer_ruby': verhoerRuby,
  'verhoer_greta': verhoerGreta,
  'verhoer_wren': verhoerWren,
  'paris': paris,
  'bahnhof': bahnhof,
  'verhoer_enzo': verhoerEnzo,
  'verhoer_zirngibl': verhoerZirngibl,
  'verhoer_hedda': verhoerHedda,
  'verhoer_voss': verhoerVoss,
  'verhoer_frank': verhoerFrank,
  'verhoer_viv': verhoerViv,
  'verhoer_dale': verhoerDale,
  'verhoer_karl': verhoerKarl,
  'verhoer_poldi': verhoerPoldi,
  'verhoer_vera': verhoerVera,
  'verhoer_falk': verhoerFalk,
  'verhoer_ferdinand': verhoerFerdinand,
  'verhoer_rosalie': verhoerRosalie,
  'verhoer_florentin': verhoerFlorentin,
  'verhoer_valentin': verhoerValentin,
  'verhoer_philippa': verhoerPhilippa,
  'verhoer_kaspar': verhoerKaspar,
  'zart_runde': zartRunde,
  'zart_stunde': zartStunde,
  'zart_klonk': zartKlonk,
  'kontor': kontor,
  'nachtradio': nachtradio,
  'raetsel': raetsel,
  'raetsel_2': raetselZwei,
  'raetsel_3': raetselDrei,
  'live': live,
  'ohne_schnitt': ohneSchnitt,
  'archiv': archiv,
  'gestaendnis': gestaendnis,
  'anklage': anklage,
  'finale': finale,
  'aufloesung': aufloesungHell,
  'aufloesung_dunkel': aufloesungDunkel,
  // Die freie Altstadt und die Beschattungen
  'altstadt': altstadt,
  'altstadt_abend': altstadtAbend,
  'altstadt_regen': altstadtRegen,
  'lichterfest': lichterfest,
  'spiel_boule': boule,
  'beschattung': beschattung,
  // Heiligabend im Haus der Detektei
  'einer_mehr': einerMehr,
  'verhoer_fahrstuhl': verhoerFahrstuhl,
  // Ein Donnerstag in den Kammerspielen
  'kammerspiele': kammerspiele,
  'verhoer_fluestern': verhoerFluestern,
  // Mittwochnacht im Haus am Hang
  'donnerstag': donnerstag,
  'verhoer_habicht': verhoerHabicht,
  // Silvester auf der Tannenhöhe
  'hundert_stuehle': hundertStuehle,
  'fuenf_leitungen': fuenfLeitungen,
  'nachdenken': nachdenken,
  'danach': danach,
  'ganz': ganz,
  // Das zweite Buch
  'zwei_stuehle': zweiStuehle,
  'bis_mitternacht': bisMitternacht,
  'tauwetter': tauwetter,
  'haltestellen': haltestellen,
  'unterwegs': unterwegs,
  'fruehstueck': fruehstueck,
  'atempause': atempause,
  'zwei_enden': zweiEnden,
  'geleucht': geleucht,
  'dreimal': dreimal,
  'glueck_auf': glueckAuf,
  'freibad': freibad,
  'nummer_vier': nummerVier,
  'waldmeister': waldmeister,
  'von_hier': vonHier,
  'windstille': windstille,
  'sechzig': sechzig,
  'nur_eine_decke': nurEineDecke,
  'letzter_halt': letzterHalt,
  'sieben_b': siebenB,
  'dreizehn_sprossen': dreizehnSprossen,
  'igel': igel,
  'verhoer_prange': verhoerPrange,
  'verhoer_igel': verhoerIgel,
  'achtundzwanzig_saetze': achtundzwanzigSaetze,
  'da_ist_er': daIstEr,
  'alle_lachen': alleLachen,
  'neununddreissig': neununddreissig,
  'zum_zweiten': zumZweiten,
  'freies_ende': freiesEnde,
  'alle_zehn': alleZehn,
  'mit_mir': mitMir,
  'fuhre_fuenfzehn': fuhreFuenfzehn,
  'vierzehn_fuhren': vierzehnFuhren,
  'welche_zeile': welcheZeile,
  'angekommen': angekommen,
  'verhoer_pforte': verhoerPforte,
  'ohne_absender': ohneAbsender,
  'laengste_nacht': laengsteNacht,
  'verhoer_moin': verhoerMoin,
  'verhoer_hering': verhoerHering,
  'achtundzwanzig': achtundzwanzigLampen,
  'laengsseits': laengsseits,
  'ein_wort': einWort,
  'zwoelf_karten': zwoelfKarten,
  // Die Nachteinsätze
  'schleichen': schleichen,
  'schleichen_haus': schleichenHaus,
  'schleichen_sand': schleichenSand,
  'schleichen_neon': schleichenNeon,
  'schleichen_schoko': schleichenSchoko,
};

/// Kurze Einsätze ohne Schleife (Dateiname ohne Endung → Partitur).
final Map<String, Partitur Function()> stichKatalog = {
  'stich_auftakt': stichAuftakt,
  'stich_titelbild': stichTitelbild,
  'stich_runde': stichRunde,
  'stich_fund': stichFund,
  'stich_enthuellung': stichEnthuellung,
  'stich_anklage': stichAnklage,
  'stich_karte': stichKarte,
  'stich_riss': stichRiss,
  'stich_haelfte': stichHaelfte,
  'stich_treffer': stichTreffer,
  'stich_kapitel': stichKapitel,
  'stich_wahl': stichWahl,
  'stich_daneben': stichDaneben,
  'stich_abbruch': stichAbbruch,
  'stich_bericht': stichBericht,
  'stich_zeit': stichZeit,
  'stich_entdeckt': stichEntdeckt,
  'stich_entkommen': stichEntkommen,
  'stich_gefasst': stichGefasst,
  'stich_hinaus': stichHinaus,
  for (var i = 0; i <= 3; i++) 'stich_sterne$i': () => stichSterne(i),
  'stich_radio': () => nachtradioRuf(0),
  for (var i = 1; i <= 8; i++) 'stich_radio$i': () => nachtradioRuf(i),
  'stich_fipsauf': fipsauf,
  'stich_fipsschluss': fipsschluss,
  'stich_nebelauf': nebelauf,
  'stich_nebelbruecke': nebelbruecke,
  'stich_nebelschluss': nebelschluss,
  'ende_meister': endeMeister,
  'ende_teilerfolg': endeTeilerfolg,
  'ende_justizirrtum': endeJustizirrtum,
  'ende_eskalation': endeEskalation,
};

/// Musik für Filme über das Spiel. Sie liegt nicht in der App:
/// `backen.dart trailer --wav=<Ordner>`.
final Map<String, Partitur Function()> filmKatalog = {'trailer': trailer, 'lied_kapelle': liedKapelle};
