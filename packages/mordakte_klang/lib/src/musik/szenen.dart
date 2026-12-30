import 'dart:math' as math;
import 'dart:typed_data';

import '../namen.dart';
import '../zufall.dart';
import 'atmosphaeren.dart' show murmeln;
import 'grund.dart';
import 'instrumente.dart' show blech, schreibtaste, LinienArt, LinienTon, akkordeon, barklavier, celesta, filzklavier, gedaempfteStreicher, harmonium, kontrabass, linie, pizzicato, schere, spieluhr, streicher, vibraphon;
import 'menge.dart';
import 'pult.dart';
import 'rubylied.dart';

part 'szenen_anfang.dart';
part 'szenen_bahnhof.dart';
part 'szenen_buero.dart';
part 'szenen_stadt.dart';
part 'szenen_burg.dart';
part 'szenen_freibad.dart';
part 'szenen_fabrik.dart';
part 'szenen_fruehling.dart';
part 'szenen_garten.dart';
part 'szenen_gericht.dart';
part 'szenen_gipfel.dart';
part 'szenen_hafen.dart';
part 'szenen_hang.dart';
part 'szenen_haus.dart';
part 'szenen_kessel.dart';
part 'szenen_martin.dart';
part 'szenen_motel.dart';
part 'szenen_peilwagen.dart';
part 'szenen_reise.dart';
part 'szenen_herbst.dart';
part 'szenen_schule.dart';
part 'szenen_see.dart';
part 'szenen_sendung.dart';
part 'szenen_studio.dart';
part 'szenen_theater.dart';
part 'szenen_winter.dart';
part 'szenen_zahnweh.dart';
part 'szenen_ankommen.dart';
part 'szenen_haeuser.dart';
part 'szenen_erzaehlt.dart';
part 'szenen_funkhaus.dart';
part 'szenen_kammern.dart';
part 'szenen_kanal.dart';
part 'szenen_maske.dart';
part 'szenen_vorher.dart';

/// Geräusche für vorgelesene Szenen: Der Erzähler sagt „Dann gibt es einen
/// Ruck“, und es gibt einen. Wann sie fallen, steht in
/// `assets/klang/stimme/einsaetze.json` (werkstatt/einsaetze.py).
Bus szenenKlang(String name) {
  final (klang, pegel) = _katalog[name]!;
  return klang(KlangZufall(8100 + 41 * szenenNamen.toList().indexOf(name)))
    ..obertoene()
    ..pegele(pegel, decke: 0.85);
}

/// Erzeuger und Lautheit (LUFS über 400 ms).
final Map<String, (Bus Function(KlangZufall z), double)> _katalog = {
  'szene_flackern': (_flackern, -23),
  'szene_quietschen': (_quietschen, -23),
  'szene_ruck': (_ruck, -17),
  'szene_poltern': (_poltern, -19),
  'szene_steintuer': (_steintuer, -20),
  'szene_funk': (_funk, -23),
  'szene_sandsturm': (_sandsturm, -20),
  'szene_beifall': (_beifall, -20),
  'szene_wind': (_wind, -23),
  'szene_klimpern': (_klimpern, -24),
  'szene_nadeln': (_nadeln, -28),
  'szene_kuckuck': (_kuckuck, -22),
  'szene_klingel': (_klingel, -22),
  'szene_gong': (_gong, -19),
  'szene_glas': (_glas, -24),
  'szene_schere': (_schere, -25),
  'szene_klick': (_klick, -23),
  'szene_klirren': (_klirren, -25),
  'szene_gesang': (_gesang, -22),
  'szene_gesang_hoch': (_gesangHoch, -21),
  'szene_tischglocke': (_tischglocke, -21),
  'szene_lerche': (_lerche, -23),
  'szene_geist': (_geist, -19),
  'szene_handy': (_handy, -24),
  'szene_piep': (_piep, -23),
  'szene_kuechenlied': (_kuechenlied, -25),
  'szene_tropfen': (_tropfen, -25),
  'szene_pausenzeichen': (_pausenzeichen, -24),
  'szene_pausenband': (_pausenband, -24),
  'szene_kessel': (_kessel, -27),
  'szene_schwer': (_schwer, -20),
  'szene_tram': (_tram, -25),
  'szene_ruder': (_ruder, -25),
  'szene_hufe': (_hufe, -23),
  'szene_ofen': (_ofen, -26),
  'szene_motor': (_motor, -24),
  'szene_pfeifen': (_pfeifen, -25),
  'szene_schirm': (_schirm, -20),
  'szene_sand': (_sand, -29),
  'szene_ruehren': (_ruehren, -25),
  'szene_regen': (_regen, -25),
  'szene_fluegel': (_fluegel, -23),
  'szene_schneeschritte': (_schneeschritte, -23),
  'szene_dosen': (_dosen, -22),
  'szene_grammophon': (_grammophon, -23),
  'szene_haengt': (_haengt, -23),
  'szene_knoepfe': (_knoepfe, -22),
  'szene_feldtelefon': (_feldtelefon, -23),
  'szene_sturmklingel': (_sturmklingel, -20),
  'szene_motorstirbt': (_motorstirbt, -22),
  'szene_niesen': (_niesen, -21),
  'szene_brunnen': (_brunnen, -24),
  'szene_einschenken': (_einschenken, -27),
  'szene_schreibmaschine': (_schreibmaschine, -23),
  'szene_tanzfunk': (_tanzfunk, -24),
  'szene_spieluhr': (_spieluhrlied, -24),
  'szene_bleistift': (_bleistift, -26),
  'szene_eiskasten': (_eiskasten, -30),
  'szene_kurbel': (_kurbel, -23),
  'szene_seil': (_seil, -27),
  'szene_abgelaufen': (_abgelaufen, -25),
  'szene_ausgang': (_ausgang, -23),
  'szene_oper': (_oper, -25),
  'szene_mast': (_mast, -23),
  'szene_hupe': (_hupe, -25),
  'szene_plopp': (_plopp, -22),
  'szene_sieb': (_sieb, -26),
  'szene_teppich': (_teppich, -24),
  'szene_schluessel': (_schluessel, -23),
  'szene_taube': (_taube, -25),
  'szene_kreide': (_kreide, -27),
  'szene_hecke': (_hecke, -23),
  'szene_stiefel': (_stiefel, -25),
  'szene_waschbaer': (_waschbaer, -25),
  'szene_regenende': (_regenende, -26),
  'szene_plane': (_plane, -23),
  'szene_schnarchen': (_schnarchen, -27),
  'szene_bienenband': (_bienenband, -25),
  'szene_schwimmen': (_schwimmen, -27),
  'szene_muenze': (_muenze, -28),
  'szene_schaufel': (_schaufel, -26),
  'szene_summt': (_summt, -26),
  'szene_hupehoeflich': (_hupehoeflich, -26),
  'szene_uhrenchor': (_uhrenchor, -21),
  'szene_kirche': (_kirche, -25),
  'szene_stechuhr': (_stechuhr, -23),
  'szene_zughalt': (_zughalt, -18),
  'szene_lichtaus': (_lichtaus, -20),
  'szene_bellen': (_bellen, -20),
  'szene_hundeniesen': (_hundeniesen, -22),
  'szene_winseln': (_winseln, -24),
  'szene_hundegaehnen': (_hundegaehnen, -23),
  'szene_klavierende': (_klavierende, -19),
  'szene_klavierdunkel': (_klavierdunkel, -21),
  'szene_taschenuhren': (_taschenuhren, -24),
  'szene_bettsinkt': (_bettsinkt, -21),
  'szene_skier': (_skier, -21),
  'szene_schneewehe': (_schneewehe, -20),
  'szene_schnarchkunst': (_schnarchkunst, -22),
  'szene_schnarchlied': (_schnarchlied, -22),
  'szene_uhrensechs': (_uhrensechs, -24),
  'szene_fraese': (_fraese, -18),
  'szene_anfahrt': (_anfahrt, -19),
  'szene_bergpfiff': (_bergpfiff, -21),
  'szene_vorbei': (_vorbei, -22),
  'szene_einfahrt': (_einfahrt, -19),
  'szene_ladentuer': (_ladentuer, -24),
  'szene_heizrohr': (_heizrohr, -24),
  'szene_schriftkratzen': (_schriftkratzen, -26),
  'szene_harmonium': (_harmonium, -23),
  'szene_zweitestrophe': (_zweitestrophe, -20),
  'szene_strophefern': (_strophefern, -23),
  'szene_strassenchor': (_strassenchor, -20),
  'szene_klatschen': (_klatschen, -21),
  'szene_triebwagen': (_triebwagen, -22),
  'szene_triebwagenan': (_triebwagenAn, -21),
  'szene_bahnhofsgong': (_bahnhofsgong, -22),
  'szene_lautsprecher': (_lautsprecher, -26),
  'szene_gloeckchenfort': (_gloeckchenfort, -24),
  'szene_seilrad': (_seilrad, -21),
  'szene_seilhalt': (_seilhalt, -20),
  'szene_dreimal': (_dreimal, -22),
  'szene_dreimalzurueck': (_dreimalzurueck, -25),
  'szene_streckentelefon': (_streckentelefon, -22),
  'szene_gansimkasten': (_gansImKasten, -23),
  'szene_gans': (_gans, -20),
  'szene_huehner': (_huehner, -24),
  'szene_scheit': (_scheit, -26),
  'szene_finster': (_finster, -21),
  'szene_lichtan': (_lichtan, -23),
  'szene_uhrruck': (_uhrruck, -24),
  'szene_schneuzen': (_schneuzen, -23),
  'szene_studioaus': (_studioaus, -19),
  'szene_studioan': (_studioan, -20),
  'szene_kiesacht': (_kiesacht, -21),
  'szene_schrei': (_schrei, -15),
  'szene_schreischritte': (_schreischritte, -19),
  'szene_rotlicht': (_rotlicht, -20),
  'szene_eisregen': (_eisregen, -26),
  'szene_spikes': (_spikes, -24),
  'szene_dolchklick': (_dolchklick, -24),
  'szene_dolchstumm': (_dolchstumm, -23),
  'szene_rueckspulen': (_rueckspulen, -24),
  'szene_scherbe': (_scherbe, -25),
  'szene_absatzfuenf': ((z) => _absatz(z, 5), -22),
  'szene_absatzdrei': ((z) => _absatz(z, 3), -22),
  'szene_blechpst': (_blechpst, -24),
  'szene_buegel': (_buegel, -26),
  'szene_teller': (_teller, -20),
  'szene_zweimalquietsch': (_zweimalquietsch, -23),
  'szene_gleichtippen': (_gleichtippen, -25),
  'szene_haselmaus': (_haselmaus, -28),
  'szene_nassekapelle': (_nassekapelle, -23),
  'szene_glockevondover': (_glockevondover, -23),
  'szene_kuehlschrank': (_kuehlschrank, -26),
  'szene_pulthebt': (_pulthebt, -20),
  'szene_klinke': (_klinke, -25),
  'szene_stoppuhr': (_stoppuhr, -26),
  'szene_reis': (_reis, -27),
  'szene_tuerwind': (_tuerwind, -23),
  'szene_husten': (_husten, -26),
  'szene_abkuehlung': (_abkuehlung, -26),
  'szene_knie': (_knie, -25),
  'szene_aufgelegt': (_aufgelegt, -23),
  'szene_halbschlag': (_halbschlag, -23),
  'szene_kiesteller': (_kiesteller, -21),
  'szene_parkettleise': (_parkettleise, -27),
  'szene_schildbrummt': (_schildbrummt, -27),
  'szene_schildganz': (_schildan, -23),
  'szene_schilddrei': (((z) => _schildan(z, aus: 3.4)), -23),
  'szene_flamingogong': (_flamingogong, -20),
  'szene_haemmern': (_haemmern, -21),
  'szene_letzternagel': (_letzternagel, -22),
  'szene_dreimalflackern': (_dreimalflackern, -20),
  'szene_sturmtuer': (_sturmtuer, -17),
  'szene_seitentuer': (_seitentuer, -19),
  'szene_abfluss': (_abfluss, -21),
  'szene_nasserschwan': (_nasserschwan, -25),
  'szene_helenaan': (_helenaan, -18),
  'szene_helenahustet': (_helenahustet, -24),
  'szene_auge': (_auge, -18),
  'szene_wandzurueck': (_wandzurueck, -16),
  'szene_tassezittert': (_tassezittert, -25),
  'szene_spuleflattert': (_spuleflattert, -24),
  'szene_pelikan': (_pelikan, -23),
  'szene_moewe': (_moewe, -24),
  'szene_brueckenruf': (((z) => _brueckensirene(z, const [(0.05, 3.2)])), -24),
  'szene_brueckezweimal': (((z) => _brueckensirene(z, const [(0.05, 0.75), (1.15, 0.8)], bewegt: 4.2)), -23),
  'szene_standuhracht': (((z) => _standuhr(z, 8)), -23),
  'szene_standuhrneun': (((z) => _standuhr(z, 9)), -23),
  'szene_fax': (_fax, -25),
  'szene_faxriss': (((z) => _fax(z, abgerissen: true)), -25),
  'szene_insbecken': (_insbecken, -21),
  'szene_vivsklavier': (_vivsklavier, -22),
  'szene_vivsganz': (((z) => _vivsklavier(z, stumm: false)), -22),
  'szene_vivsummt': (_vivsummt, -26),
  'szene_wagentuer': (_wagentuerzu, -20),
  'szene_zweiwagen': (_zweiwagen, -22),
  'szene_wagenfort': (_wagenfort, -22),
  'szene_registrierkasse': (_registrierkasse, -22),
  'szene_indenkaffee': (_indenkaffee, -28),
  'szene_loeffelspringen': (_loeffelspringen, -19),
  'szene_wagenlichtaus': (_wagenlichtaus, -27),
  'szene_schluckauf': (_schluckauf, -22),
  'szene_pressen': (_pressen, -24),
  'szene_birnen': (_birnen, -28),
  'szene_siegelbruch': (_siegelbruch, -25),
  'szene_siebenschritte': (_siebenschritte, -23),
  'szene_spieluhrlangsam': (_spieluhrlangsam, -23),
  'szene_bildweg': (_bildweg, -27),
  'szene_kiesmaus': (_kiesmaus, -32),
  'szene_testton': (_testton, -28),
  'szene_geburtstag': (_geburtstag, -20),
  'szene_gongsieben': (_gongsieben, -23),
  'szene_dachschnee': (_dachschnee, -23),
  'szene_kaffeemaschine': (_kaffeemaschine, -19),
  'szene_lasterpfuetze': (_lasterpfuetze, -21),
  'szene_viertassen': (_viertassen, -25),
  'szene_ping': (_ping, -24),
  'szene_fahrstuhl': (_fahrstuhlPing, -25),
  'szene_klavierfaehrt': (_klavierfaehrt, -24),
  'szene_fahrstuhlwacht': (_fahrstuhlwacht, -27),
  'szene_viertakt': (_viertakt, -25),
  'szene_dreihaende': (_dreihaende, -23),
  'szene_allesingen': (_allesingen, -22),
  'szene_heiligabendglocken': (_heiligabendglocken, -23),
  'szene_loeffelradio': (_loeffelradio, -28),
  'szene_klingelradio': (_klingelradio, -26),
  'szene_milotreppe': (_milotreppe, -23),
  'szene_briefschlitz': (_briefschlitz, -27),
  'szene_schnabel': (_schnabel, -28),
  'szene_bushalt': (_bushalt, -25),
  'szene_vieleloeffel': (_vieleloeffel, -28),
  'szene_skelett': (_skelett, -29),
  'szene_blattlacht': (_blattlacht, -23),
  'szene_saallacht': (_saallacht, -22),
  'szene_einerlacht': (_einerlacht, -28),
  'szene_vorhangschnee': (_vorhangschnee, -21),
  'szene_saalredet': (_saalredet, -23),
  'szene_marliesweg': (_marliesweg, -26),
  'szene_saalwaehlt': (_saalwaehlt, -24),
  'szene_tutet': (_tutet, -27),
  'szene_saaldunkel': (_saaldunkel, -29),
  'szene_saalsteht': (_saalsteht, -20),
  'szene_huestuhr': (_huestuhr, -25),
  'szene_donnerblech': (_donnerblech, -18),
  'szene_donnerfunk': (_donnerfunk, -25),
  'szene_hoererschwingt': (_hoererschwingt, -28),
  'szene_papierrutscht': (_papierrutscht, -34),
  'szene_untertasse': (_untertasse, -25),
  'szene_theatergong': (_theatergong, -21),
  'szene_freizeichen': (_freizeichen, -28),
  'szene_rohrdreimal': (_rohrdreimal, -28),
  'szene_reglerhoch': (_reglerhoch, -30),
  'szene_vorhangauf': (_vorhangauf, -26),
  'szene_lampefaellt': (_lampefaellt, -26),
  'szene_standuhrsechs': (((z) => _standuhr(z, 6)), -25),
  'szene_klavierrollt': (_klavierrollt, -22),
  'szene_allerennen': (_allerennen, -22),
  'szene_metronom': (_metronom, -28),
  'szene_einton': (_einton, -29),
  'szene_schiefesc': (_schiefesCnah, -23),
  'szene_viertoene': (_viertoene, -25),
  'szene_klavierdeckel': (_klavierdeckel, -28),
  'szene_rohrpost': (_rohrpost, -21),
  'szene_rohrhinauf': (_rohrhinauf, -24),
  'szene_waeschewagen': (_waeschewagen, -25),
  'szene_zimmerradio': (_zimmerradio, -29),
  'szene_leiserjubel': (_leiserjubel, -28),
  'szene_zweilachen': (_zweilachen, -29),
  'szene_schuettelt': (_schuettelt, -28),
  'szene_waehlscheibe': (_waehlscheibe, -25),
  'szene_viermalticken': (_viermalticken, -30),
  'szene_schniefen': (_schniefen, -28),
  'szene_zweicent': (_zweicent, -26),
  'szene_standuhrelf': (((z) => _standuhr(z, 11)), -25),
  'szene_standuhrzwoelf': (((z) => _standuhr(z, 12)), -25),
  'szene_standuhrvier': (((z) => _standuhr(z, 4)), -26),
  'szene_seileins': (((z) => _seilglocke(z, 1)), -24),
  'szene_seilzwei': (((z) => _seilglocke(z, 2, zurueck: 2)), -24),
  'szene_seildrei': (((z) => _seilglocke(z, 3)), -24),
  'szene_seilvier': (((z) => _seilglocke(z, 4)), -24),
  'szene_seilfuenf': (((z) => _seilglocke(z, 5, zurueck: 1, pause: 2.6)), -24),
  'szene_seilsechs': (((z) => _seilglocke(z, 6, zurueck: 7)), -24),
  'szene_seilnochmal': (((z) => _seilglocke(z, 2)), -24),
  'szene_seilsturm': (_seilsturm, -22),
  'szene_gondelan': (_gondelan, -23),
  'szene_stromweg': (_stromweg, -24),
  'szene_aggregat': (_aggregat, -24),
  'szene_rostlacht': (_rostlacht, -26),
  'szene_stoepsel': (_stoepsel, -26),
  'szene_anderthalb': (_anderthalb, -29),
  'szene_hallodu': (_hallodu, -25),
  'szene_dreitakte': (_dreitakte, -28),
  'szene_achtblaetter': (_achtblaetter, -26),
  'szene_bandjubel': (_bandjubel, -20),
  'szene_spulehaelt': (_spulehaelt, -23),
  'szene_lautsprecheratem': (_lautsprecheratem, -29),
  'szene_siebenstuehle': (_siebenstuehle, -26),
  'szene_setztsich': (_setztsich, -28),
  'szene_uhrengleich': (_uhrengleich, -26),
  'szene_haken': (_haken, -30),
  'szene_klappstuhl': (_klappstuhl, -26),
  'szene_klappstuhlzu': (_klappstuhlzu, -24),
  'szene_stuehlezu': (_stuehlezu, -20),
  'szene_gespraecheaus': (_gespraecheaus, -24),
  'szene_domradio': (_domradio, -23),
  'szene_hundertatmen': (_hundertatmen, -27),
  'szene_kartezittert': (_kartezittert, -32),
  'szene_walzerklatscht': (_walzerklatscht, -24),
  'szene_tuerschnee': (_tuerschnee, -25),
  'szene_klatschttuer': (_klatschttuer, -21),
  'szene_klatschenab': (_klatschenab, -21),
  'szene_gondelgeht': (_gondelgeht, -26),
  'szene_seilhaelt': (_seilhaelt, -26),
  'szene_kuchengabel': (_kuchengabel, -26),
  'szene_bandschnitt': (_bandschnitt, -25),
  'szene_amtsrufdrei': (((z) => _amtsruf(z, 3)), -22),
  'szene_amtsrufab': (((z) => _amtsruf(z, 1, ab: true)), -23),
  'szene_seilsingt': (_seilsingt, -28),
  'szene_gondelschwankt': (_gondelschwankt, -27),
  'szene_lichtbraun': (_lichtbraun, -23),
  'szene_kabelrollt': (_kabelrollt, -25),
  'szene_hauruck': (_hauruck, -21),
  'szene_ruckrampe': (_ruckrampe, -20),
  'szene_windhoertauf': (_windhoertauf, -25),
  'szene_zeigerspringt': (_zeigerspringt, -25),
  'szene_allemikrofone': (_allemikrofone, -25),
  'szene_mitternacht': (_mitternacht, -19),
  'szene_umarmung': (_umarmung, -20),
  'szene_dreilieder': (_dreilieder, -23),
  'szene_kerzeaus': (_kerzeaus, -28),
  'szene_lichtreihum': (_lichtreihum, -25),
  'szene_wunderkerze': (_wunderkerze, -27),
  'szene_fragenregen': (_fragenregen, -24),
  'szene_stempelrad': (_stempelrad, -27),
  'szene_stempelab': (_stempelab, -26),
  'szene_dritterschrank': (_dritterschrank, -26),
  'szene_dreilachen': (_dreilachen, -24),
  'szene_hundertschlaf': (_hundertschlaf, -29),
  'szene_stempelei': (_stempelei, -25),
  'szene_telefonstuhl': (_telefonstuhl, -28),
  'szene_uhrennach': (_uhrennach, -31),
  'szene_kreischt': (_kreischt, -23),
  'szene_leerruf': (((z) => _amtsruf(z, 2, leer: true)), -25),
  'szene_leerrufeins': (((z) => _amtsruf(z, 1, leer: true)), -25),
  'szene_leitungatem': (_leitungatem, -28),
  'szene_fensteran': (_fensteran, -27),
  'szene_helloyou': (_helloyou, -25),
  'szene_rohrvoegel': (_rohrvoegel, -24),
  'szene_rohrlangsam': (_rohrlangsam, -22),
  'szene_rohrfern': (_rohrfern, -31),
  'szene_bassknopf': (_bassknopf, -25),
  'szene_voegelzuzweit': (((z) => _duett(z, 0.27, 1)), -22),
  'szene_voegelganz': (((z) => _duett(z, 0.34, 3, klavier: true, nach: 2.6)), -23),
  'szene_schraubenschluessel': (_schraubenschluessel, -31),
  'szene_topfleer': (_topfleer, -26),
  'szene_pappe': (_pappe, -30),
  'szene_maskenab': (_maskenab, -26),
  'szene_schneesack': (_schneesack, -20),
  'szene_fegt': (_fegt, -32),
  'szene_stufenmusik': (_stufenmusik, -26),
  'szene_reissverschluss': (_reissverschluss, -27),
  'szene_schraubt': (_schraubt, -24),
  'szene_zweischrauben': (_zweischrauben, -27),
  'szene_krone': (_krone, -26),
  'szene_rinnen': (_rinnen, -27),
  'szene_letztertropfen': (_letztertropfen, -28),
  'szene_schlittensteine': (_schlittensteine, -25),
  'szene_briefauf': (_briefauf, -27),
  'szene_alleklopfen': (_alleklopfen, -21),
  'szene_tuerkette': (_tuerkette, -26),
  'szene_turmsechs': (_turmsechs, -25),
  'szene_papierfalten': (_papierfalten, -29),
  'szene_trompete': (_trompete, -28),
  'szene_speiche': (_speiche, -28),
  'szene_antrag': (_antrag, -22),
  'szene_zugeschlagen': (_zugeschlagen, -22),
  'szene_tastenleer': (_tastenleer, -30),
  'szene_gartentor': (_gartentor, -26),
  'szene_nesselzug': (_nesselzug, -26),
  'szene_loeffelhalt': (_loeffelhalt, -29),
  'szene_lampedreimal': (_lampedreimal, -31),
  'szene_spatenerde': (_spatenerde, -25),
  'szene_elfminuten': (_elfminuten, -23),
  'szene_torlachen': (_torlachen, -25),
  'szene_albertgeht': (_albertgeht, -31),
  'szene_knabbert': (_knabbert, -34),
  'szene_panzer': (_panzer, -29),
  'szene_karpfenkuss': (_karpfenkuss, -26),
  'szene_vereinsjubel': (_vereinsjubel, -21),
  'szene_stoppuhraus': (_stoppuhraus, -34),
  'szene_konradpfeift': (_konradpfeift, -27),
  'szene_gartenglocke': (_gartenglocke, -26),
  'szene_bienenhoch': (_bienenhoch, -28),
  'szene_bienentief': (_bienentief, -28),
  'szene_wendeschleife': (_wendeschleife, -29),
  'szene_samendose': (_samendose, -30),
  'szene_strohkiste': (_strohkiste, -29),
  'szene_punktloch': (_punktloch, -29),
  'szene_tassefern': (_tassefern, -31),
  'szene_lochzange': (_lochzange, -29),
  'szene_tafelblaettert': (_tafelblaettert, -28),
  'szene_neunfische': (_neunfische, -29),
  'szene_pfeffer': (_pfeffer, -26),
  'szene_kartenstaender': (_kartenstaender, -31),
  'szene_lautsprecherknackt': (_lautsprecherknackt, -27),
  'szene_lautsprecheran': (_lautsprecheran, -29),
  'szene_giebelklappe': (_giebelklappe, -26),
  'szene_kofferspringt': (_kofferspringt, -27),
  'szene_spinnezieht': (_spinnezieht, -32),
  'szene_lichtzweimal': (_lichtzweimal, -28),
  'szene_kraehenhoch': (_kraehenhoch, -29),
  'szene_drehstuhl': (_drehstuhl, -32),
  'szene_tintetrocken': (_tintetrocken, -31),
  'szene_pontonhebt': (_pontonhebt, -29),
  'szene_friedakommt': (_friedakommt, -24),
  'szene_leinefest': (_leinefest, -27),
  'szene_tellerhoch': (_tellerhoch, -31),
  'szene_minutedunkel': (_minutedunkel, -29),
  'szene_eihaelften': (_eihaelften, -31),
  'szene_schiffsglocke': (_schiffsglocke, -26),
  'szene_knotenhaelt': (_knotenhaelt, -30),
  'szene_frachterantwortet': (_frachterantwortet, -21),
  'szene_schnurrollt': (_schnurrollt, -32),
  'szene_dreiklingeln': (_dreiklingeln, -25),
  'szene_dreivierteluhr': (_dreivierteluhr, -28),
  'szene_felsdreimal': (_felsdreimal, -26),
  'szene_felseinmal': (_felseinmal, -26),
  'szene_felsantwort': (_felsantwort, -26),
  'szene_armlehne': (_armlehne, -28),
  'szene_tunnel': (_tunnel, -26),
  'szene_blechschritte': (_blechschritte, -29),
  'szene_tuersog': (_tuersog, -29),
  'szene_ritterhand': (_ritterhand, -29),
  'szene_regalrollt': (_regalrollt, -30),
  'szene_schlossfuenf': (_schlossfuenf, -26),
  'szene_lampenreihe': (_lampenreihe, -28),
  'szene_truheraeder': (_truheraeder, -27),
  'szene_besenstiel': (_besenstiel, -27),
  'szene_dosendeckel': (_dosendeckel, -28),
  'szene_springerfaellt': (_springerfaellt, -29),
  'szene_geleuchtan': (_geleuchtan, -30),
  'szene_dohle': (_dohle, -28),
  'szene_tubaleiter': (_tubaleiter, -25),
  'szene_silberhau': (_silberhau, -28),
  'szene_aufstruempfen': (_aufstruempfen, -32),
  'szene_schuhean': (_schuhean, -28),
  'szene_gurkenglas': (_gurkenglas, -29),
  'szene_berglacht': (_berglacht, -26),
  'szene_sockenbach': (_sockenbach, -28),
  'szene_gitterauf': (_gitterauf, -26),
  'szene_wringt': (_wringt, -29),
  'szene_vogelpause': (_vogelpause, -31),
  'szene_durchreihen': (_durchreihen, -28),
  'szene_hofklatscht': (_hofklatscht, -22),
  'szene_dreiundzwanzig': (_dreiundzwanzig, -27),
  'szene_zettelwind': (_zettelwind, -30),
  'szene_dreikurz': (_dreikurz, -27),
  'szene_drehkreuz': (_drehkreuz, -29),
  'szene_oelkanne': (_oelkanne, -29),
  'szene_heckegeht': (_heckegeht, -30),
  'szene_zweizehner': (_zweizehner, -28),
  'szene_schildwendet': (_schildwendet, -28),
  'szene_rueckkopplung': (_rueckkopplung, -25),
  'szene_pumpenaus': (_pumpenaus, -26),
  'szene_trockneraus': (_trockneraus, -26),
  'szene_fritteuseaus': (_fritteuseaus, -27),
  'szene_mikroaus': (_mikroaus, -29),
  'szene_treibt': (_treibt, -28),
  'szene_absprung': (_absprung, -26),
  'szene_rundflug': (_rundflug, -26),
  'szene_fingerbeifall': (_fingerbeifall, -32),
  'szene_trillerpfeife': (_trillerpfeife, -22),
  'szene_milospringt': (_milospringt, -22),
  'szene_tauchtauf': (_tauchtauf, -26),
  'szene_milotropft': (_milotropft, -32),
  'szene_draussenspringt': (_draussenspringt, -29),
  'szene_inswasser': (_inswasser, -26),
  'szene_falkelandet': (_falkelandet, -31),
  'szene_fuessestill': (_fuessestill, -28),
  'szene_leisten': (_leisten, -27),
  'szene_pfennigdose': (_pfennigdose, -28),
  'szene_spind': (_spind, -27),
  'szene_sprungbrett': (_sprungbrett, -28),
  'szene_wespe': (_wespe, -29),
  'szene_hosentelefon': (_hosentelefon, -29),
  'szene_falkenruf': (_falkenruf, -28),
  'szene_kassenstempel': (_kassenstempel, -27),
  'szene_ruischreibt': (_ruischreibt, -29),
  // Eine Augustnacht auf dem See
  'szene_maschineaus': (_maschineaus, -26),
  'szene_ohchor': (_ohchor, -31),
  'szene_lampions': (_lampions, -31),
  'szene_schluesseldrei': (_schluesseldrei, -29),
  'szene_glasauf': (_glasauf, -28),
  'szene_glashinab': (_glashinab, -29),
  'szene_bootwasser': (_bootwasser, -26),
  'szene_schwanquietscht': (_schwanquietscht, -28),
  'szene_riemen': (_riemen, -29),
  'szene_bootlegtan': (_bootlegtan, -28),
  'szene_deckelab': (_deckelab, -28),
  'szene_muellerlaeuft': (_muellerlaeuft, -25),
  'szene_tock': (_tock, -30),
  'szene_glockeeinmal': (_glockeeinmal, -26),
  'szene_eiklopft': (_eiklopft, -29),
  'szene_klebeband': (_klebeband, -27),
  'szene_tascheschnappt': (_tascheschnappt, -29),
  'szene_lachtfern': (_lachtfern, -33),
  'szene_dreitoene': (_dreitoene, -30),
  'szene_musterkoffer': (_musterkoffer, -29),
  'szene_massband': (_massband, -29),
  'szene_massbandlang': (_massbandlang, -29),
  'szene_uhrohr': (_uhrohr, -31),
  'szene_zweitassen': (_zweitassen, -30),
  'szene_amselzweite': (_amselzweite, -26),
  'szene_sternfaellt': (_sternfaellt, -35),
  'szene_herrensingen': (_herrensingen, -32),
  'szene_laternefern': (_laternefern, -33),
  'szene_hakenschluessel': (_hakenschluessel, -30),
  'szene_eierdeckel': (_eierdeckel, -29),
  'szene_tischeruecken': (_tischeruecken, -28),
  'szene_amselpiep': (_amselpiep, -32),
  'szene_entequakt': (_entequakt, -28),
  'szene_pfannehaelften': (_pfannehaelften, -28),
  'szene_zeitungauf': (_zeitungauf, -29),
  'szene_linealstrich': (_linealstrich, -31),
  'szene_deckeaus': (_deckeaus, -28),
  'szene_magnetklack': (_magnetklack, -27),
  'szene_ausdemwasser': (_ausdemwasser, -28),
  'szene_liedkoenigskinder': (_liedkoenigskinder, -27),
  'szene_lieduebernsee': (_lieduebernsee, -27),
  'szene_liedsternlein': (_liedsternlein, -27),
  'szene_liedlaterne': (_liedlaterne, -27),
  'szene_liedgedanken': (_liedgedanken, -27),
  // Klasse sieben b schweigt
  'szene_schulgong': (_schulgong, -24),
  'szene_kichert': (_kichert, -29),
  'szene_eimermurmeln': (_eimermurmeln, -26),
  'szene_glaslacht': (_glaslacht, -29),
  'szene_schwingtuer': (_schwingtuer, -27),
  'szene_schleichfuenf': (_schleichfuenf, -30),
  'szene_klettverschluss': (_klettverschluss, -28),
  'szene_sprossenab': (_sprossenab, -28),
  'szene_kuppelknackt': (_kuppelknackt, -29),
  'szene_kinderrad': (_kinderrad, -28),
  'szene_kinderklingel': (_kinderklingel, -27),
  'szene_vierloeffel': (_vierloeffel, -26),
  'szene_reisszwecke': (_reisszwecke, -29),
  'szene_raeuspern': (_raeuspern, -28),
  'szene_giselawaechst': (_giselawaechst, -36),
  'szene_heftzu': (_heftzu, -27),
  'szene_dreistufen': (_dreistufen, -27),
  'szene_tiefluft': (_tiefluft, -30),
  'szene_haendehoch': (_haendehoch, -31),
  'szene_haelftenknistern': (_haelftenknistern, -29),
  'szene_koepfearme': (_koepfearme, -31),
  'szene_aquariumfern': (_aquariumfern, -36),
  'szene_blattwandert': (_blattwandert, -29),
  'szene_klassedreht': (_klassedreht, -30),
  'szene_zerreisst': (_zerreisst, -26),
  'szene_dreibissen': (_dreibissen, -31),
  'szene_zettelregen': (_zettelregen, -28),
  'szene_rohrdreht': (_rohrdreht, -30),
  'szene_prangesingt': (_prangesingt, -31),
  'szene_kopierzug': (_kopierzug, -28),
  'szene_linealtwang': (_linealtwang, -27),
  'szene_pingpong': (_pingpong, -28),
  'szene_ballrollt': (_ballrollt, -28),
  'szene_elfhickser': (_elfhickser, -28),
  'szene_brotpapier': (_brotpapier, -29),
  'szene_brotdose': (_brotdose, -28),
  'szene_kreideordnen': (_kreideordnen, -30),
  'szene_teetakt': (_teetakt, -29),
  'szene_kugelklick': (_kugelklick, -28),
  'szene_leimpinsel': (_leimpinsel, -30),
  'szene_hammerluft': (_hammerluft, -26),
  'szene_leimplumps': (_leimplumps, -28),
  'szene_topfzieht': (_topfzieht, -26),
  'szene_dosestill': (_dosestill, -30),
  'szene_becherkippt': (_becherkippt, -27),
  'szene_durcheinander': (_durcheinander, -27),
  'szene_pfeifrunde': (_pfeifrunde, -27),
  'szene_kreidebricht': (_kreidebricht, -27),
  'szene_rohrblatt': (_rohrblatt, -29),
  'szene_kuppelaechzt': (_kuppelaechzt, -25),
  'szene_kuppelauf': (_kuppelauf, -26),
  'szene_hallenlacht': (_hallenlacht, -27),
  'szene_kniebeuge': (_kniebeuge, -29),
  'szene_schlossrund': (_schlossrund, -27),
  'szene_fussrutscht': (_fussrutscht, -28),
  'szene_pokalwackelt': (_pokalwackelt, -28),
  'szene_brotspringt': (_brotspringt, -26),
  'szene_globusdreht': (_globusdreht, -28),
  'szene_karteischub': (_karteischub, -27),
  'szene_dachpfanne': (_dachpfanne, -24),
  'szene_eimerfaellt': (_eimerfaellt, -24),
  'szene_uhrenluecke': (_uhrenluecke, -28),
  'szene_renateeilt': (_renateeilt, -26),
  'szene_plitsch': (_plitsch, -29),
  'szene_plitschzwei': (_plitschzwei, -29),
  'szene_achtuhren': (_achtuhren, -24),
  'szene_rathausacht': (_rathausacht, -23),
  'szene_uhrraeuspert': (_uhrraeuspert, -27),
  'szene_rathaustickt': (_rathaustickt, -27),
  'szene_zwoelfkoepfe': (_zwoelfkoepfe, -28),
  'szene_staffelei': (_staffelei, -25),
  'szene_bankknarrt': (_bankknarrt, -28),
  'szene_rolleauf': (_rolleauf, -27),
  'szene_ansgarlacht': (_ansgarlacht, -24),
  'szene_igel': (_igel, -30),
  'szene_igelschlaf': (_igelschlaf, -32),
  'szene_zeilereisst': (_zeilereisst, -29),
  'szene_blockzettel': (_blockzettel, -29),
  'szene_durchgestrichen': (_durchgestrichen, -29),
  'szene_unterschrift': (_unterschrift, -30),
  'szene_unterschriftlangsam': (_unterschriftlangsam, -30),
  'szene_renatelacht': (_renatelacht, -24),
  'szene_zehnlachen': (_zehnlachen, -23),
  'szene_buchplumps': (_buchplumps, -25),
  'szene_zehnschritte': (_zehnschritte, -27),
  'szene_eddasummt': (_eddasummt, -26),
  'szene_saalsummt': (_saalsummt, -24),
  'szene_apfelauktion': (_apfelauktion, -25),
  'szene_hammerfaellt': (_hammerfaellt, -23),
  'szene_ventilator': (_ventilator, -28),
  'szene_handschuhbeifall': (_handschuhbeifall, -24),
  'szene_tickhuepfer': (_tickhuepfer, -24),
  'szene_richterklopft': (_richterklopft, -24),
  'szene_hammerleise': (_hammerleise, -30),
  'szene_mappezu': (_mappezu, -24),
  'szene_viereimer': (_viereimer, -24),
  'szene_eineimer': (_eineimer, -27),
  'szene_regenlaut': (_regenlaut, -24),
  'szene_vierpling': (_vierpling, -24),
  'szene_einpling': (_einpling, -26),
  'szene_tastentelefon': (_tastentelefon, -27),
  'szene_flurtelefon': (_flurtelefon, -28),
  'szene_hustenweg': (_hustenweg, -24),
  'szene_einerhustet': (_einerhustet, -25),
  'szene_eichentuer': (_eichentuer, -24),
  'szene_einensumm': (_einensumm, -26),
  'szene_summtab': (_summtab, -26),
  'szene_wagensummt': (_wagensummt, -24),
  'szene_teeglaeser': (_teeglaeser, -25),
  'szene_kartenblaettern': (_kartenblaettern, -26),
  'szene_langeblaettern': (_langeblaettern, -26),
  'szene_dreiuhrenum': (_dreiuhrenum, -27),
  'szene_kameraklopft': (_kameraklopft, -24),
  'szene_zwoelfstuehle': (_zwoelfstuehle, -26),
  'szene_kurzbeifall': (_kurzbeifall, -25),
  'szene_wintertonband': (_wintertonband, -26),
  'szene_dienersummt': (_dienersummt, -26),
  'szene_dienerzuende': (_dienerzuende, -25),
  'szene_treppensingt': (_treppensingt, -23),
  'szene_muenzerollt': (_muenzerollt, -26),
  'szene_muenzelegt': (_muenzelegt, -26),
  'szene_geigewarm': (_geigewarm, -26),
  'szene_zweibleistifte': (_zweibleistifte, -31),
  'szene_dackelschnarcht': (_dackelschnarcht, -29),
  'szene_duscheregnet': (_duscheregnet, -27),
  'szene_hausseufzt': (_hausseufzt, -26),
  'szene_modellbahn': (_modellbahn, -27),
  'szene_kesselzufrieden': (_kesselzufrieden, -26),
  'szene_rohrwird': (_rohrwird, -28),
  'szene_dreistempel': (_dreistempel, -25),
  'szene_birnenbiss': (_birnenbiss, -30),
  'szene_ofenuhr': (_ofenuhr, -30),
  'szene_ofenglut': (_ofenglut, -31),
  'szene_birnedreht': (_birnedreht, -29),
  'szene_ruderhymne': (_ruderhymne, -28),
  'szene_beschwerdewalzer': (_beschwerdewalzer, -26),
  'szene_festpfiff': (_festpfiff, -25),
  'szene_abendpfiff': (_abendpfiff, -28),
  'szene_festgeige': (_festgeige, -24),
  'szene_tropfenaufdema': (_tropfenaufdema, -25),
  'szene_tropfenpause': (_tropfenpause, -26),
  'szene_streichholz': (_streichholz, -27),
  'szene_laternenkette': (_laternenkette, -25),
  'szene_marktklatscht': (_marktklatscht, -25),
  'szene_radinfis': (_radinfis, -26),
  'szene_zweibesen': (_zweibesen, -29),
  'szene_mittwochstango': (_mittwochstango, -25),
  'szene_kinderjubel': (_kinderjubel, -24),
  'szene_futterdose': (_futterdose, -26),
  'szene_brunnenwalzer': (_brunnenwalzer, -28),
  'szene_handglocke': (_handglocke, -26),
  'szene_abgeholt': (_abgeholt, -25),
  'szene_saalruhig': (_saalruhig, -28),
  'szene_blattfaellt': (_blattfaellt, -34),
  'szene_handtascheauf': (_handtascheauf, -29),
  'szene_handtaschezu': (_handtaschezu, -28),
  'szene_faecher': (_faecher, -30),
  'szene_faecherzu': (_faecherzu, -28),
  'szene_wannentelefon': (_wannentelefon, -31),
  'szene_zobeltelefon': (_zobeltelefon, -27),
  'szene_aufdiezwei': (_aufdiezwei, -27),
  'szene_handschuhe': (_handschuhe, -31),
  'szene_dickesbuch': (_dickesbuch, -26),
  'szene_roehrenkorb': (_roehrenkorb, -28),
  'szene_bandschritte': (_bandschritte, -28),
  'szene_packstroh': (_packstroh, -29),
  'szene_apfelreibt': (_apfelreibt, -30),
  'szene_lieferwagen': (_lieferwagen, -28),
  'szene_eimerrueckt': (_eimerrueckt, -28),
  'szene_hundkette': (_hundkette, -25),
  'szene_hundfroh': (_hundfroh, -27),
  'szene_staubfinger': (_staubfinger, -31),
  // Das Haus am Hang im Schnee
  'szene_busfort': (_busfort, -24),
  'szene_laternezwoelf': (_laternezwoelf, -27),
  'szene_laternestopp': (_laternestopp, -23),
  'szene_laterneleise': (_laterneleise, -31),
  'szene_schneetuer': (_schneetuer, -24),
  'szene_stolzegeht': (_stolzegeht, -27),
  'szene_rohreknacken': (_rohreknacken, -31),
  'szene_hausschuhe': (_hausschuhe, -29),
  'szene_rohratmet': (_rohratmet, -27),
  'szene_rohrstumpf': (_rohrstumpf, -26),
  'szene_zwoelfreden': (_zwoelfreden, -23),
  'szene_schnarchstopp': (_schnarchstopp, -28),
  'szene_chrrr': (_chrrr, -28),
  'szene_laternedreht': (_laternedreht, -30),
  'szene_druckknoepfe': (_druckknoepfe, -26),
  'szene_sockenlauf': (_sockenlauf, -27),
  'szene_zehnleitungen': (_zehnleitungen, -28),
  'szene_handbreit': (_handbreit, -31),
  'szene_handbreitzu': (_handbreitzu, -30),
  'szene_klirrendesa': ((z) => _tiefesaton(z, klirrt: true), -24),
  'szene_tiefesa': ((z) => _tiefesaton(z, klirrt: false), -24),
  'szene_messingklappe': (_messingklappe, -26),
  'szene_standuhrzwei': (_standuhrzwei, -23),
  'szene_zollstock': (_zollstock, -27),
  'szene_dreizehnaus': (_dreizehnaus, -24),
  'szene_tasserohr': (_tasserohr, -26),
  'szene_deckelplopp': (_deckelplopp, -29),
  'szene_sonjalacht': (_sonjalacht, -24),
  'szene_seiteglatt': (_seiteglatt, -31),
  'szene_namenszug': (_namenszug, -30),
  'szene_stiftklopft': (_stiftklopft, -27),
  'szene_schneepflug': (_schneepflug, -24),
  'szene_eiszapfen': (_eiszapfen, -29),
  'szene_sofaschnee': (_sofaschnee, -27),
  'szene_neunstreifen': (_neunstreifen, -26),
  'szene_hausklack': (_hausklack, -24),
  'szene_gummistiefel': (_gummistiefel, -25),
  'szene_fensterauf': (_fensterauf, -27),
  'szene_ersterbus': (_ersterbus, -26),
  'szene_stiftfaellt': (_stiftfaellt, -28),
  'szene_aushangglatt': (_aushangglatt, -30),
  'szene_fernrohrdreht': (_fernrohrdreht, -31),
  'szene_poliert': (_poliert, -30),
  'szene_kissenrohr': (_kissenrohr, -26),
  'szene_fissummt': (_fissummt, -28),
  'szene_stimmgabel': (_stimmgabel, -28),
  'szene_radlehnt': (_radlehnt, -27),
  'szene_walterklingelt': (_walterklingelt, -26),
  'szene_rohreinmal': (_rohreinmal, -25),
  'szene_einunddreissig': (_einunddreissig, -24),
  'szene_hundertzettel': (_hundertzettel, -30),
  'szene_glashaube': (_glashaube, -28),
  'szene_blaetternagel': (_blaetternagel, -29),
  'szene_hebelzug': (_hebelzug, -25),
  'szene_zweiklack': (_zweiklack, -26),
  'szene_pfortenfenster': (_pfortenfenster, -28),
  'szene_uniformjacke': (_uniformjacke, -30),
  'szene_staubpusten': (_staubpusten, -26),
  'szene_sesseldreht': (_sesseldreht, -29),
  'szene_buechserutscht': (_buechserutscht, -29),
  'szene_sonjastopp': (_sonjastopp, -28),
  // Der Dezember an den Landungsbrücken
  'szene_stiegehinauf': (_stiegehinauf, -26),
  'szene_siebenundzwanzig': (_siebenundzwanzig, -26),
  'szene_klappeinmal': (_klappeinmal, -27),
  'szene_eisketten': (_eisketten, -30),
  'szene_saegewerk': (_saegewerk, -31),
  'szene_schlafreden': (_schlafreden, -31),
  'szene_leerersack': (_leererSack, -30),
  'szene_stiegepoltert': (_stiegepoltert, -24),
  'szene_aermelhoch': (_aermelhoch, -31),
  'szene_kastenrollt': (_kastenrollt, -26),
  'szene_leerung': (_leerung, -26),
  'szene_speicherlacht': (_speicherlacht, -24),
  'szene_lesezeichen': (_lesezeichen, -31),
  'szene_farbtopf': (_farbtopf, -28),
  'szene_keksfaehrt': (_keksfaehrt, -31),
  'szene_buegelt': (_buegelt, -29),
  'szene_seilschwer': (_seilschwer, -28),
  'szene_heringseimer': (_heringseimer, -27),
  'szene_westefolie': (_westefolie, -30),
  'szene_schnallendrei': (_schnallendrei, -28),
  'szene_lampenkiste': (_lampenkiste, -28),
  'szene_lampenan28': (_lampenan28, -26),
  'szene_lampenaus28': (_lampenaus28, -27),
  'szene_esperanza': (_esperanza, -25),
  'szene_hundantwortet': (_hundantwortet, -23),
  'szene_friedaspringt': (_friedaspringt, -25),
  'szene_flaggehoch': (_flaggehoch, -28),
  'szene_eisenwand': (_eisenwand, -25),
  'szene_leinewurf': (_leinewurf, -27),
  'szene_eimerhinauf': (_eimerhinauf, -26),
  'szene_deckelriecht': (_deckelriecht, -29),
  'szene_flockefort': (_flockefort, -34),
  'szene_lampeda': (_lampeda, -28),
  'szene_tonneblinkt': (_tonneblinkt, -31),
  'szene_megafon': (_megafon, -26),
  'szene_leiterherunter': (_leiterherunter, -27),
  'szene_schal': (_schal, -32),
  'szene_wandvorbei': (_wandvorbei, -25),
  'szene_einundvierzig': (_einundvierzig, -27),
  'szene_gummiband': (_gummiband, -29),
  'szene_walterpfeift': (_walterpfeift, -29),
  'szene_bankdrei': (_bankdrei, -30),
  'szene_kinderlieder': (_kinderlieder, -28),
  'szene_pfannezischt': (_pfannezischt, -28),
  'szene_rucksackwecker': (_rucksackwecker, -28),
  'szene_tiefesc': (_tiefesc, -27),
  'szene_deckswinde': (_deckswinde, -27),
  'szene_glockeesperanza': (_glockeesperanza, -26),
  'szene_kaibaum': (_kaibaum, -31),
  'szene_briefanfaenge': (_briefanfaenge, -29),
  'szene_rollschuhzwei': (_rollschuhzwei, -29),
  'szene_tresorleer': (_tresorleer, -28),
  'szene_fahnenfach': (_fahnenfach, -31),
  'szene_steuerrad': (_steuerrad, -29),
  'szene_vertragdurch': (_vertragdurch, -28),
  'szene_fischeis': (_fischeis, -30),
  'szene_einwortklapp': (_einwortklapp, -28),
  'szene_ventilknall': (_ventilknall, -20),
  'szene_nebelpfeife': (_nebelpfeife, -18),
  'szene_rohrwandert': (_rohrwandert, -25),
  'szene_laternenhaken': (_laternenhaken, -27),
  'szene_hahnglocke': (_hahnglocke, -23),
  'szene_hoftelefon': (_hoftelefon, -20),
  'szene_drahtschnee': (_drahtschnee, -23),
  'szene_flurzwoelf': (_flurzwoelf, -21),
  'szene_spiegelboden': (_spiegelboden, -26),
  'szene_praline': (_praline, -27),
  'szene_spachtelwalzer': (_spachtelwalzer, -25),
  'szene_summenklingel': (_summenklingel, -25),
  'szene_loeffelglas': (_loeffelglas, -24),
  'szene_haselnuss': (_haselnuss, -28),
  'szene_gurkenbiss': (_gurkenbiss, -22),
  'szene_dosengluckst': (_dosengluckst, -27),
  'szene_wachloch': (_wachloch, -27),
  'szene_tafelbricht': (_tafelbricht, -26),
  'szene_tassenebenan': (_tassenebenan, -29),
  'szene_klong': (_klong, -25),
  'szene_torsechs': (_torsechs, -22),
  'szene_kinderlachen': (_kinderlachen, -22),
  'szene_tablettfaellt': (_tablettfaellt, -19),
  'szene_kohlengrunz': (_kohlengrunz, -26),
  'szene_bretterhusten': (_bretterhusten, -25),
  'szene_kesselpling': (_kesselpling, -26),
  'szene_ersterkratzer': (_ersterkratzer, -28),
  'szene_leiseeins': (_leiseeins, -28),
  'szene_leisezwei': (_leisezwei, -28),
  'szene_hohlklopfen': (_hohlklopfen, -26),
  'szene_sprachrohr': (_sprachrohr, -24),
  'szene_schwarzpapier': (_schwarzpapier, -24),
  'szene_bueste': (_bueste, -21),
  'szene_sendersuche_1': (((z) => _sendersuche(z, 1)), -26),
  'szene_sendersuche_2': (((z) => _sendersuche(z, 2)), -26),
  'szene_sendersuche_3': (((z) => _sendersuche(z, 3)), -26),
  'szene_sendersuche_4': (((z) => _sendersuche(z, 4)), -26),
  'szene_muster': (_muster, -23),
  'szene_radioaus': (_radioaus, -24),
  'szene_bilddreht': (_bilddreht, -23),
  'szene_zeugenwaage': (_zeugenwaage, -20),
  'szene_frachtschein': (_frachtschein, -21),
  'szene_inderhoehe': (_inderhoehe, -26),
  'szene_bergstation': (_bergstation, -20),
  'szene_hustenreiz_1': (((z) => _hustenreiz(z, 1)), -27),
  'szene_hustenreiz_2': (((z) => _hustenreiz(z, 2)), -27),
  'szene_hustenreiz_3': (((z) => _hustenreiz(z, 3)), -27),
  'szene_bonbonmhm_1': (((z) => _bonbonmhm(z, 1)), -26),
  'szene_bonbonmhm_2': (((z) => _bonbonmhm(z, 2)), -26),
  'szene_bonbonmhm_3': (((z) => _bonbonmhm(z, 3)), -26),
  'szene_haelftenton_1': (((z) => _haelftenton(z, 1)), -23),
  'szene_haelftenton_2': (((z) => _haelftenton(z, 2)), -23),
  'szene_haelftenton_3': (((z) => _haelftenton(z, 3)), -23),
  'szene_haelftenton_4': (((z) => _haelftenton(z, 4)), -23),
  'szene_atemuhr': (_atemuhr, -26),
  'szene_atemlos': (_atemlos, -25),
  'szene_glockegreifen': (_glockegreifen, -26),
  'szene_aufblicken': (_aufblicken, -26),
  'szene_kohlenklappe': (_kohlenklappe, -22),
  'szene_kreidequietscht': (_kreidequietscht, -25),
  'szene_dreipaar': (_dreipaar, -26),
  'szene_streichholzhoeflich': (_streichholzhoeflich, -26),
  'szene_dreirohre': (_dreirohre, -27),
  'szene_klonkfern': (_klonkfern, -32),
  'szene_klonkhaus': (_klonkhaus, -21),
  'szene_schmatzen': (_schmatzen, -24),
  'szene_rohrlacht': (_rohrlacht, -24),
  'szene_wasserziel': (_wasserziel, -28),
  'szene_bohneteller': (_bohneteller, -27),
  'szene_scheinfrisst': (_scheinfrisst, -26),
  'szene_kauenstoppt': (_kauenstoppt, -29),
  'szene_stadtpfiff': (_stadtpfiff, -20),
  'szene_klonkzuletzt': (_klonkzuletzt, -24),
  'szene_spanfeuer': (_spanfeuer, -26),
  'szene_eistaut': (_eistaut, -24),
  'szene_sternsinger': (_sternsinger, -25),
  'szene_kakaoscheibe': (_kakaoscheibe, -25),
  'szene_ruehrholz': (_ruehrholz, -25),
  'szene_neunatmen': (_neunatmen, -29),
  'szene_lappen': (_lappen, -25),
  'szene_lappenhalt': (_lappenhalt, -26),
  'szene_nurlappen': (_nurlappen, -29),
  'szene_scheibekratzt': (_scheibekratzt, -26),
  'szene_heizunggrunzt': (_heizunggrunzt, -23),
  'szene_grunztleise': (_grunztleise, -29),
  'szene_zeugegrunzt': (_zeugegrunzt, -24),
  'szene_grunztempoert': (_grunztempoert, -23),
  'szene_valentinlacht': (_valentinlacht, -23),
  'szene_dreiklatscht': (_dreiklatscht, -25),
  'szene_zahnfaden': (_zahnfaden, -28),
  'szene_tuerfliegt': (_tuerfliegt, -21),
  'szene_zahnplopp': (_zahnplopp, -24),
  'szene_letztescheibe': (_letztescheibe, -24),
  'szene_fadenstraff': (_fadenstraff, -27),
  'szene_baumnadelt': (_baumnadelt, -24),
  'szene_krapfenbiss': (_krapfenbiss, -23),
  'szene_dachrinnen': (_dachrinnen, -25),
  'szene_schneebrett': (_schneebrett, -20),
  'szene_lochtlangsam': (_lochtlangsam, -24),
  'szene_kassestimmt': (_kassestimmt, -22),
  'szene_sternschnuppe': (_sternschnuppe, -28),
  'szene_geduldhorn': (_geduldhorn, -22),
  'szene_dachziegel': (_dachziegel, -20),
  'szene_bushaelt': (_bushaelt, -23),
  'szene_busfaehrt': (_busfaehrt, -23),
  'szene_zaehneputzen': (_zaehneputzen, -25),
  'szene_landungsbruecken': (_landungsbruecken, -23),
  'szene_schneeglocke': (_schneeglocke, -20),
  'szene_schubladenhopp': (_schubladenhopp, -20),
  'szene_schneehaufen': (_schneehaufen, -22),
  'szene_hauswaechst': (_hauswaechst, -27),
  'szene_treppensitz': (_treppensitz, -27),
  'szene_lufthalten': (_lufthalten, -29),
  'szene_luftraus': (_luftraus, -28),
  'szene_kerzeweg': (_kerzeweg, -28),
  'szene_chemiekasten': (_chemiekasten, -26),
  'szene_flaschesteht': (_flaschesteht, -22),
  'szene_teezweimal': (_teezweimal, -25),
  'szene_schiebefenster': (_schiebefenster, -23),
  'szene_tassespuelt': (_tassespuelt, -23),
  'szene_katzeputzt': (_katzeputzt, -28),
  'szene_butterhart': (_butterhart, -33),
  'szene_fegtfern': (_fegtfern, -28),
  'szene_hundertgeraeusche': (_hundertgeraeusche, -27),
  'szene_heizungseufzt': (_heizungseufzt, -24),
  'szene_tellerquietscht': (_tellerquietscht, -25),
  'szene_tellerblitzt': (_tellerblitzt, -26),
  'szene_zugtutso': (_zugtutso, -27),
  'szene_fremderbalkon': (_fremderbalkon, -25),
  'szene_gluckst': (_gluckst, -26),
  'szene_esel': (_esel, -24),
  'szene_kuh': (_kuh, -24),
  'szene_uebtfloete': (_uebtfloete, -26),
  'szene_pudding': (_pudding, -26),
  'szene_nachrichten': (_nachrichten, -28),
  'szene_nachrichtenflut': (_nachrichtenflut, -27),
  'szene_tonnengesang': (_tonnengesang, -26),
  'szene_stabdrei': (_stabdrei, -25),
  'szene_tauben': (_tauben, -26),
  'szene_tabletts': (_tabletts, -26),
  'szene_walzespielt': (_walzespielt, -26),
  'szene_walzeaus': (_walzeaus, -27),
  'szene_tanzschritt': (_tanzschritt, -26),
  'szene_stepptanz': (_stepptanz, -26),
  'szene_schlittenfahrt': (_schlittenfahrt, -26),
  'szene_ruettelbett': (_ruettelbett, -26),
  'szene_gameshow': (_gameshow, -26),
  'szene_rasenmaeher': (_rasenmaeher, -26),
  'szene_knaecke': (_knaecke, -28),
  'szene_kaugummi': (_kaugummi, -28),
  'szene_rauschzimmer': (_rauschzimmer, -28),
  'szene_liedweg': (_liedweg, -26),
  'szene_kaffeehaut': (_kaffeehaut, -30),
  'szene_jukeboxfalsch': (_jukeboxfalsch, -26),
  'szene_waschkueche': (_waschkueche, -28),
  'szene_tintelaeuft': (_tintelaeuft, -27),
  'szene_allesehen': (_allesehen, -26),
  'szene_ueberhoert': (_ueberhoert, -32),
  'szene_wandkommt': (_wandkommt, -26),
  'szene_zweischweigen': (_zweischweigen, -32),
  'szene_heisererwind': (_heisererwind, -28),
  'szene_ohnee': (_ohnee, -26),
  'szene_buchtropft': (_buchtropft, -29),
  'szene_rueckblick_1': (_rueckblick1, -26),
  'szene_rueckblick_2': (_rueckblick2, -26),
  'szene_rueckblick_3': (_rueckblick3, -26),
  'szene_schimpft': (_schimpft, -26),
  'szene_bauchtasche': (_bauchtasche, -28),
  'szene_neunzehnloeffel': (_neunzehnloeffel, -26),
  'szene_ollisteht': (_ollisteht, -29),
  'szene_brotkruste': (_brotkruste, -30),
  'szene_streuwagen': (_streuwagen, -28),
  'szene_grossgaehnt': (_grossgaehnt, -26),
  'szene_feuergeht': (_feuergeht, -26),
  'szene_verstummt_1': (_verstummt1, -29),
  'szene_verstummt_2': (_verstummt2, -29),
  'szene_verstummt_3': (_verstummt3, -29),
  'szene_allereden': (_allereden, -26),
  'szene_zugluft': (_zugluft, -28),
  'szene_fuchsbellt': (_fuchsbellt, -28),
  'szene_anrufbeantworter': (_anrufbeantworter, -26),
  'szene_ashcombe': (_ashcombe, -28),
  'szene_tasseschiebt': (_tasseschiebt, -29),
  'szene_stuhlpetzt': (_stuhlpetzt, -29),
  'szene_heizluefter': (_heizluefter, -31),
  'szene_sechsschritte': (_sechsschritte, -27),
  'szene_tellerlos': (_tellerlos, -27),
  'szene_bildwand': (_bildwand, -31),
  'szene_legtauf': (_legtauf, -29),
  'szene_passtnicht': (_passtnicht, -26),
  'szene_buegelweg': (_buegelweg, -26),
  'szene_falscherbote': (_falscherbote, -28),
  'szene_rufleise': (_rufleise, -29),
  'szene_mundzu': (_mundzu, -28),
  'szene_marliesrennt': (_marliesrennt, -26),
  'szene_bandecke': (_bandecke, -29),
  'szene_massbandheim': (_massbandheim, -26),
  'szene_dreinoten': (_dreinoten, -28),
  'szene_vierundzwanzig': (_vierundzwanzig, -30),
  'szene_buerstehin': (_buerstehin, -30),
  'szene_kaffeegegangen': (_kaffeegegangen, -28),
  'szene_gondelschlaeft': (_gondelschlaeft, -28),
  'szene_hausschlaeft': (_hausschlaeft, -30),
  'szene_nichtsmehr': (_nichtsmehr, -26),
  'szene_tautropft': (_tautropft, -28),
  'szene_urlaubsstempel': (_urlaubsstempel, -26),
  'szene_ausschnittbuero': (_ausschnittbuero, -29),
  'szene_gefaengnisglocke': (_gefaengnisglocke, -26),
  'szene_scheibeklopf': (_scheibeklopf, -28),
  'szene_stiefelquietscht': (_stiefelquietscht, -26),
  'szene_hoeflich_1': ((z) => _hoeflich(z, const [(62, 1, 'a'), (64, 1, 'u'), (60, 1.4, 'i'), (57, 1.6, 'a')], raeuspert: false), -26),
  'szene_hoeflich_2': ((z) => _hoeflich(z, const [(48, 0.8, 'o'), (50, 0.8, 'e'), (52, 1, 'a'), (48, 0.8, 'e'), (45, 1.6, 'a')], raeuspert: true), -26),
  'szene_hoeflich_3': ((z) => _hoeflich(z, const [(59, 1, 'a'), (59, 0.6, 'e'), (64, 1.2, 'i'), (62, 0.8, 'e'), (62, 0.6, 'a'), (64, 1.8, 'm')], raeuspert: false), -26),
  'szene_hahnzu': (_hahnzu, -26),
  'szene_beckenlampe': (_beckenlampe, -27),
  'szene_salatseufzt': (_salatseufzt, -27),
  'szene_schnarchfilter': (_schnarchfilter, -25),
  'szene_schnarchmuehle': (_schnarchmuehle, -25),
  'szene_schnarchsieb': (_schnarchsieb, -25),
  'szene_schnarchkanne': (_schnarchkanne, -26),
  'szene_zacken': (_zacken, -27),
  'szene_dumpferschlag': (_dumpferschlag, -25),
  'szene_spatzenbad': (_spatzenbad, -27),
  'szene_butterreise': (_butterreise, -27),
  'szene_tomateschlapp': (_tomateschlapp, -29),
  'szene_kleinemuenze': (_kleinemuenze, -27),
  'szene_strickmantel': (_strickmantel, -28),
  'szene_sturmabbruch': (_sturmabbruch, -22),
  'szene_sandlid': (_sandlid, -30),
  'szene_kamelgross': ((z) => _kamelklagt(z, 74, 1.5), -25),
  'szene_kamelklein': ((z) => _kamelklagt(z, 172, 0.9), -26),
  'szene_vanille': (_vanille, -27),
  'szene_sternkoenigin': (_sternkoenigin, -27),
  'szene_knopfblick': (_knopfblick, -28),
  'szene_knopfheben': (_knopfheben, -28),
  'szene_stempelteig': (_stempelteig, -27),
  'szene_laternenseil': (_laternenseil, -27),
  'szene_sonnenbrand': (_sonnenbrand, -27),
  'szene_unterstreicht': (_unterstreicht, -28),
  'szene_satzzu': (_satzzu, -26),
  'szene_wuestenhochzeit': (_wuestenhochzeit, -27),
  'szene_wischlied_1': ((z) => _wischlied(z, 0), -26),
  'szene_wischlied_2': ((z) => _wischlied(z, 1), -26),
  'szene_wischlied_3': ((z) => _wischlied(z, 2), -26),
  'szene_torklavier': (_torklavier, -24),
  'szene_schluessellochplausch_1': ((z) => _schluessellochplausch(z, 0), -27),
  'szene_schluessellochplausch_2': ((z) => _schluessellochplausch(z, 1), -27),
  'szene_schluessellochplausch_3': ((z) => _schluessellochplausch(z, 2), -27),
  'szene_toreins': (_toreins, -28),
  'szene_insregal': (_insregal, -25),
  'szene_nachttinte': (_nachttinte, -27),
  'szene_waechteruhr': (_waechteruhr, -28),
  'szene_flockenfuss_1': ((z) => _flockenfuss(z, 93), -26),
  'szene_flockenfuss_2': ((z) => _flockenfuss(z, 90), -25),
  'szene_flockenfuss_3': ((z) => _flockenfuss(z, 86), -26),
  'szene_flockenfuss_4': ((z) => _flockenfuss(z, 81), -26),
  'szene_mausschlaeft': (_mausschlaeft, -26),
  'szene_handabdruecke': (_handabdruecke, -27),
  'szene_schornsteinleer': (_schornsteinleer, -28),
  'szene_uhrdurchwand': (_uhrdurchwand, -28),
  'szene_dreimuenzen': (_dreimuenzen, -28),
  'szene_rudertfort': (_rudertfort, -27),
  'szene_taureisst': (_taureisst, -27),
  'szene_ohnelenker': (_ohnelenker, -26),
  'szene_entevorfahrt': (_entevorfahrt, -28),
  'szene_stabscheu': (_stabscheu, -31),
  'szene_stabvonselbst': (_stabvonselbst, -27),
  'szene_einesaite': (_eineSaite, -26),
  'szene_haubekratzt': (_haubekratzt, -28),
  'szene_zweigverrat': (_zweigverrat, -29),
  'szene_deckelgong': (_deckelgong, -24),
  'szene_buechleinklopft': (_buechleinklopft, -28),
  'szene_hartkissen': (_hartkissen, -27),
  'szene_walzenende': (_walzenende, -26),
  'szene_ellbogenklopft': (_ellbogenklopft, -27),
  'szene_loeffelkanne': (_loeffelkanne, -26),
  'szene_riegelzurueck': (_riegelzurueck, -27),
  'szene_bogenbricht': (_bogenbricht, -25),
  'szene_lederhammer': (_lederhammer, -27),
  'szene_dielemeine': (_dielemeine, -28),
  'szene_hohesc': (_hohesc, -20),
  'szene_stabundglocke': (_stabundglocke, -23),
  'szene_elfzwoelf': (_elfzwoelf, -23),
  'szene_kerzumkerz': (_kerzumkerz, -25),
  'szene_nachlinks': (_nachlinks, -25),
};

int _n(double s) => (s * musikRate).round();

Bus _raum(Float64List p, {required Raum raum, double hall = 0.3, double nach = 1.0}) {
  final hoch = Filter.hoch(38);
  for (var i = 0; i < p.length; i++) {
    p[i] = hoch.schritt(p[i]);
  }
  final q = Probe.mono(p);
  kanten(q, ein: 0.001, aus: 0.03);
  final b = Bus(p.length + _n(nach), ring: false)..mische(q, 0);
  b.addiere(raum.hall(b), hall);
  b.blende(ein: 0.001, aus: nach * 0.7);
  return b;
}

void _stoss(Float64List p, KlangZufall z, double ab, double a, double tau, Filter f) {
  final i0 = _n(ab), n = math.min(p.length - i0, _n(tau * 7));
  for (var i = 0; i < n; i++) {
    p[i0 + i] += f.schritt(z.rauschen()) * a * math.min(1, i / 16) * math.exp(-i / (tau * musikRate));
  }
}

void _moden(Float64List p, KlangZufall z, double ab, double a, List<(double, double, double)> koerper) {
  for (final (f, g, t60) in koerper) {
    mode(p, f * (0.98 + 0.04 * z.naechste()), a * g, t60, ab: _n(ab), phase: 0.4 * z.naechste());
  }
}

/// Der Strom setzt aus und kommt wieder: Lampen brummen, knistern, stottern.
Bus _flackern(KlangZufall z) {
  const an = [(0.02, 0.10), (0.19, 0.06), (0.33, 0.22), (0.62, 0.05), (0.71, 0.09), (0.94, 0.04), (1.05, 0.62)];
  final p = Float64List(_n(1.9));
  final knister = Filter.band(4200, q: 0.8);
  for (final (ab, dauer) in an) {
    final i0 = _n(ab), n = _n(dauer);
    var ph = 0.0;
    for (var i = 0; i < n && i0 + i < p.length; i++) {
      final s = i / musikRate;
      ph += zweiPi * 100 / musikRate;
      final h = weich(s / 0.004) * weich((dauer - s) / 0.02) * (0.7 + 0.5 * math.exp(-s / 0.05));
      // Netzbrummen mit vielen Obertönen, wie eine alte Röhre.
      var x = 0.0;
      for (final (k, a) in const [(1, 0.5), (2, 0.55), (3, 0.3), (5, 0.24), (7, 0.18), (11, 0.1), (17, 0.06)]) {
        x += a * math.sin(k * ph + 0.7 * k);
      }
      p[i0 + i] += 0.30 * h * x + 0.10 * h * knister.schritt(z.rauschen()) * (z.naechste() < 0.02 ? 6 : 1);
    }
    _stoss(p, z, ab, 0.5, 0.002, Filter.band(2600, q: 0.7));
    _moden(p, z, ab, 0.16, const [(1450, 1, 0.03), (3300, 0.7, 0.02)]);
  }
  return _raum(p, raum: Raum.neu(0.4, vor: 0.006, dumpf: 0.5, samen: 931), hall: 0.18, nach: 0.4);
}

/// Die Eisentür in der Angel: ein Quietschen, das sich hochschraubt wie eine Katze.
Bus _quietschen(KlangZufall z) {
  const dauer = 1.75;
  final p = Float64List(_n(dauer + 0.05));
  final f1 = Filter.band(1350, q: 3.5), f2 = Filter.band(2700, q: 4), f3 = Filter.band(4300, q: 3);
  final zittern = Wanderer(z, 13);
  var ph = 0.0, ruck = 0.0;
  for (var i = 0; i < _n(dauer); i++) {
    final u = i / _n(dauer);
    // Miau: hinauf, halten, hinunter.
    final f = 560 + 520 * weich(u / 0.35) - 330 * weich((u - 0.62) / 0.38) + 26 * zittern.schritt();
    ph += f / musikRate;
    ruck += (28 + 42 * u) / musikRate;
    final saege = 2 * (ph - ph.floorToDouble()) - 1;
    final haften = 0.45 + 0.55 * math.pow(1 - (ruck - ruck.floorToDouble()), 2);
    final h = weich(u / 0.08) * weich((1 - u) / 0.22) * (0.65 + 0.35 * math.sin(math.pi * u));
    final x = saege * haften + 0.05 * z.rauschen();
    p[i] = h * (0.22 * x + 0.8 * f1.schritt(x) + 0.5 * f2.schritt(x) + 0.25 * f3.schritt(x));
  }
  return _raum(p, raum: Raum.gewoelbe(), hall: 0.45, nach: 1.8);
}

/// Der Zug bleibt mit einem Ruck stehen: Puffer schlagen aufeinander, Wagen
/// für Wagen, und im Speisewagen klirren die Gläser.
Bus _ruck(KlangZufall z) {
  final p = Float64List(_n(2.6));
  var a = 1.0;
  for (final ab in const [0.01, 0.17, 0.31, 0.46]) {
    _stoss(p, z, ab, 0.9 * a, 0.018, Filter.tief(500));
    _moden(p, z, ab, 0.55 * a, const [(46, 1, 0.35), (73, 0.8, 0.26), (118, 0.5, 0.18), (236, 0.25, 0.12)]);
    _moden(p, z, ab + 0.004, 0.16 * a, const [(523, 1, 0.30), (871, 0.8, 0.24), (1390, 0.6, 0.18), (2240, 0.4, 0.12)]);
    a *= 0.55;
  }
  for (var t = 0.10; t < 1.7; t += 0.02 + 0.09 * z.naechste()) {
    final g = math.exp(-t / 0.55) * (0.3 + 0.7 * z.naechste());
    final f = 2600 + 2900 * z.naechste();
    mode(p, f, 0.10 * g, 0.09 + 0.12 * z.naechste(), ab: _n(t));
    mode(p, f * 1.62, 0.05 * g, 0.06, ab: _n(t));
  }
  return _raum(p, raum: Raum.neu(0.7, vor: 0.008, dumpf: 0.6, samen: 932), hall: 0.25, nach: 0.8);
}

/// Hinter der Wand fällt etwas Schweres zu Boden, dann noch etwas Kleines.
Bus _poltern(KlangZufall z) {
  final p = Float64List(_n(1.5));
  for (final (ab, a) in const [(0.01, 1.0), (0.21, 0.45), (0.29, 0.3), (0.62, 0.16)]) {
    _stoss(p, z, ab, 0.8 * a, 0.022, Filter.tief(260));
    _moden(p, z, ab, 0.7 * a, const [(54, 1, 0.24), (88, 0.9, 0.17), (143, 0.5, 0.11), (270, 0.2, 0.06)]);
  }
  final wand = Filter.tief(620);
  for (var i = 0; i < p.length; i++) {
    p[i] = wand.schritt(p[i]);
  }
  return _raum(p, raum: Raum.neu(0.6, vor: 0.012, dumpf: 0.8, samen: 933), hall: 0.35, nach: 0.7);
}

/// Alle stemmen sich gegen die Steintür: Stein mahlt auf Stein, dann steht sie.
Bus _steintuer(KlangZufall z) {
  const dauer = 2.6;
  final p = Float64List(_n(dauer + 0.7));
  final r = RosaRauschen(z), tief = Filter.tief(130), mahl = Filter.band(420, q: 0.7), koernig = Filter.band(1500, q: 0.6);
  final kraft = Wanderer(z, 3.2), rauh = Wanderer(z, 45);
  var ruck = 0.0;
  for (var i = 0; i < _n(dauer); i++) {
    final u = i / _n(dauer), w = r.schritt();
    // Haften und Gleiten: anfangs in Rucken, dann rutscht sie.
    ruck += (9 + 17 * u + 3 * kraft.schritt()) / musikRate;
    final zahn = ruck - ruck.floorToDouble(), haft = math.exp(-zahn * (3.2 - 2.2 * u));
    final h = weich(u / 0.10) * weich((1 - u) / 0.07) * (0.75 + 0.35 * kraft.schritt());
    p[i] = h * haft * (1.5 * tief.schritt(w) + 1.1 * mahl.schritt(w) + 0.35 * koernig.schritt(w) * (0.6 + 0.8 * rauh.schritt().abs()));
  }
  _stoss(p, z, dauer - 0.06, 0.9, 0.03, Filter.tief(300));
  _moden(p, z, dauer - 0.06, 0.6, const [(43, 1, 0.5), (69, 0.8, 0.36), (107, 0.4, 0.22)]);
  for (var t = dauer; t < dauer + 0.55; t += 0.01 + 0.05 * z.naechste()) {
    mode(p, 1500 + 3000 * z.naechste(), 0.05 * z.naechste(), 0.012, ab: _n(t));
  }
  return _raum(p, raum: Raum.gewoelbe(), hall: 0.35, nach: 2.0);
}

/// Das Funkgerät im Zelt: Rauschen bricht auf, ein Pfeifen sucht die Frequenz.
Bus _funk(KlangZufall z) {
  const dauer = 2.3;
  final p = Float64List(_n(dauer));
  final hoch = Filter.hoch(420), tief = Filter.tief(2700, q: 1.1), schwund = Wanderer(z, 4), drift = Wanderer(z, 2.2);
  var ph = 0.0;
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate, u = s / dauer;
    final f = 1500 - 900 * weich((u - 0.12) / 0.35) + 420 * weich((u - 0.55) / 0.3) + 60 * drift.schritt();
    ph += zweiPi * f / musikRate;
    final pfeif = 0.22 * weich((u - 0.10) / 0.08) * weich((0.86 - u) / 0.2) * math.sin(ph);
    var x = 0.34 * z.rauschen() * (0.65 + 0.5 * schwund.schritt()) + pfeif;
    if (z.naechste() < 0.0011) x += 2.6 * z.rauschen();
    x = tief.schritt(hoch.schritt(x));
    // Der kleine Lautsprecher übersteuert.
    p[i] = math.atan(2.4 * x) * weich(s / 0.006) * (s > dauer - 0.16 ? 0.25 + 0.75 * weich((dauer - 0.10 - s) / 0.05) : 1) * weich((dauer - s) / 0.01);
  }
  _stoss(p, z, 0.0, 0.6, 0.003, Filter.band(1700, q: 0.7));
  _stoss(p, z, dauer - 0.05, 0.5, 0.003, Filter.band(1700, q: 0.7));
  return _raum(p, raum: Raum.neu(0.25, vor: 0.003, dumpf: 0.7, samen: 934), hall: 0.12, nach: 0.25);
}

/// Der Sandsturm fällt über das Lager: eine Wand aus Wind, Sand prasselt auf
/// die Zeltbahn, und die Bahn schlägt.
Bus _sandsturm(KlangZufall z) {
  const dauer = 5.6;
  final p = Float64List(_n(dauer));
  double wucht(double t) => weich(t / 1.5) * weich((dauer - t) / 2.6);
  final r = RosaRauschen(z), tief = Filter.tief(240), heul = Filter.band(520, q: 2.2), heul2 = Filter.band(760, q: 2.8), sand = Filter.band(4300, q: 0.6);
  final boe = Wanderer(z, 1.4), boe2 = Wanderer(z, 0.9), prassel = Wanderer(z, 60);
  for (var i = 0; i < p.length; i++) {
    final h = wucht(i / musikRate), w = r.schritt();
    p[i] = h * (1.0 * tief.schritt(w) + 1.5 * heul.schritt(w) * (0.55 + 0.45 * boe.schritt()) + 1.1 * heul2.schritt(w) * (0.5 + 0.5 * boe2.schritt()) + 0.17 * h * sand.schritt(z.rauschen()) * (0.6 + 0.9 * prassel.schritt().abs()));
  }
  for (var t = 0.7; t < dauer - 1.2; t += 0.09 + 0.12 * z.naechste()) {
    final a = wucht(t) * (0.3 + 0.7 * z.naechste());
    _stoss(p, z, t, 0.5 * a, 0.016, Filter.band(190, q: 0.7));
    _stoss(p, z, t + 0.004, 0.16 * a, 0.007, Filter.band(1100, q: 0.7));
  }
  return _raum(p, raum: Raum.neu(0.5, vor: 0.006, dumpf: 0.8, samen: 935), hall: 0.15, nach: 0.5);
}

/// Beifall im Raum: vierzehn Paar Hände, jedes mit eigenem Takt und eigener
/// Höhe. Erst zögert einer, dann klatschen alle, am Ende hören sie nacheinander auf.
Bus _beifall(KlangZufall z) {
  const dauer = 4.4;
  final b = Bus(_n(dauer + 0.2), ring: false);
  for (var wer = 0; wer < 14; wer++) {
    final p = Float64List(_n(dauer + 0.1));
    final takt = 0.19 + 0.10 * z.naechste(), hoehe = 850 + 1300 * z.naechste(), nah = 0.35 + 0.65 * z.naechste();
    final ende = dauer - 1.7 * z.naechste();
    for (var t = wer == 0 ? 0.01 : 0.10 + 0.55 * z.naechste(); t < ende; t += takt * (0.9 + 0.2 * z.naechste())) {
      final a = nah * (0.7 + 0.3 * z.naechste()) * weich((ende - t) / 0.9);
      _stoss(p, z, t, 1.5 * a, 0.0045, Filter.band(hoehe * (0.93 + 0.14 * z.naechste()), q: 1.3));
      _stoss(p, z, t + 0.0012, 0.5 * a, 0.0016, Filter.band(3600, q: 0.6));
    }
    b.mische(Probe.mono(p), 0, lage: -0.8 + 1.6 * wer / 13);
  }
  final r = Raum.neu(0.9, vor: 0.010, dumpf: 0.55, samen: 936);
  b.addiere(r.hall(b), 0.4);
  b.blende(ein: 0.001, aus: 0.5);
  return b;
}

/// „Bei Westwind singt das Schloss“: Wind in Schächten, zwei hohle Töne, die
/// steigen und fallen.
Bus _wind(KlangZufall z) {
  const dauer = 4.6;
  final p = Float64List(_n(dauer));
  final r = RosaRauschen(z), tief = Filter.tief(300);
  final boe = Wanderer(z, 0.8), zittern = Wanderer(z, 5);
  // Schwingende Säulen: schmale Bänder, deren Mitte mit der Böe wandert.
  final y = [0.0, 0.0, 0.0, 0.0];
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate, u = s / dauer;
    final kraft = weich(u / 0.35) * weich((1 - u) / 0.45) * (0.8 + 0.3 * boe.schritt());
    final w = r.schritt();
    var x = 0.55 * tief.schritt(w) * kraft;
    for (var k = 0; k < 2; k++) {
      final f = (k == 0 ? 392 : 587) * (0.80 + 0.26 * kraft + 0.012 * zittern.schritt());
      final c = 2 * 0.9986 * math.cos(zweiPi * f / musikRate);
      final neu = c * y[2 * k] - 0.9986 * 0.9986 * y[2 * k + 1] + w * 0.020;
      y[2 * k + 1] = y[2 * k];
      y[2 * k] = neu;
      x += (k == 0 ? 0.5 : 0.28) * neu * kraft * kraft;
    }
    p[i] = x;
  }
  return _raum(p, raum: Raum.gewoelbe(), hall: 0.5, nach: 1.6);
}

/// Ein Taler fällt in die Blechdose, springt und kreiselt aus.
Bus _klimpern(KlangZufall z) {
  final p = Float64List(_n(1.6));
  void klang(double t, double a) {
    _moden(p, z, t, 0.30 * a, const [(3120, 1, 0.22), (5040, 0.8, 0.16), (7230, 0.5, 0.10)]);
    _moden(p, z, t, 0.34 * a, const [(640, 0.7, 0.10), (1130, 1, 0.14), (1870, 0.6, 0.09)]);
    _stoss(p, z, t, 0.35 * a, 0.0012, Filter.hoch(2500));
  }

  var t = 0.01, a = 1.0;
  for (final weiter in const [0.17, 0.12, 0.085, 0.06]) {
    klang(t, a);
    t += weiter;
    a *= 0.66;
  }
  // Der Rand läuft immer schneller um.
  for (var schritt = 0.055; schritt > 0.014; schritt *= 0.93) {
    klang(t, 0.16 + 0.05 * z.naechste());
    t += schritt;
  }
  return _raum(p, raum: Raum.neu(0.45, vor: 0.004, dumpf: 0.5, samen: 937), hall: 0.22, nach: 0.5);
}

/// Stricknadeln: zwei Maschen, dünnes Metall, ruhige Hand.
Bus _nadeln(KlangZufall z) {
  final p = Float64List(_n(1.7));
  for (final (t, a) in const [(0.01, 0.8), (0.12, 0.5), (0.36, 1.0), (0.45, 0.5), (0.74, 0.8), (0.86, 0.5), (1.12, 1.0), (1.21, 0.5)]) {
    final ab = t + 0.015 * z.naechste();
    _moden(p, z, ab, 0.24 * a, const [(2380, 1, 0.035), (3910, 0.9, 0.028), (6120, 0.5, 0.02)]);
    _stoss(p, z, ab, 0.5 * a, 0.0011, Filter.band(3400, q: 0.7));
  }
  return _raum(p, raum: Raum.neu(0.25, vor: 0.003, dumpf: 0.6, samen: 938), hall: 0.12, nach: 0.2);
}

/// Die Kuckucksuhr im Flur: Das Türchen klappt auf, zwei gedackte Holzpfeifen
/// rufen eine kleine Terz, dahinter schnauft der Balg.
Bus _kuckuck(KlangZufall z) {
  final p = Float64List(_n(1.7));
  _stoss(p, z, 0.0, 0.5, 0.004, Filter.band(1300, q: 0.8));
  _moden(p, z, 0.0, 0.2, const [(640, 1, 0.05), (1210, 0.6, 0.03)]);
  void pfeife(double ab, double dauer, double f) {
    final hauch = Filter.band(f * 2.1, q: 1.2), anblasen = Filter.band(f * 3, q: 2);
    var ph = 0.0;
    for (var i = 0; i < _n(dauer) && _n(ab) + i < p.length; i++) {
      final s = i / musikRate, h = weich(s / 0.022) * weich((dauer - s) / 0.05);
      // Der Ton steigt beim Anblasen und sackt mit dem Balg ab.
      ph += zweiPi * f * (1 - 0.018 * math.exp(-s / 0.018) - 0.007 * s / dauer) / musikRate;
      // Gedackt: fast nur ungerade Teiltöne.
      final ton = math.sin(ph) + 0.10 * math.sin(3 * ph) + 0.03 * math.sin(2 * ph) + 0.03 * math.sin(5 * ph);
      final w = z.rauschen();
      p[_n(ab) + i] += h * (0.5 * ton + 0.10 * hauch.schritt(w) + 0.5 * math.exp(-s / 0.014) * anblasen.schritt(w));
    }
  }

  pfeife(0.16, 0.24, 659);
  pfeife(0.52, 0.42, 554);
  _stoss(p, z, 1.22, 0.4, 0.004, Filter.band(1000, q: 0.8));
  _moden(p, z, 1.22, 0.18, const [(520, 1, 0.05), (980, 0.6, 0.03)]);
  return _raum(p, raum: Raum.neu(0.5, vor: 0.007, dumpf: 0.6, samen: 939), hall: 0.3, nach: 0.7);
}

/// Türklingel aus Messing, zweimal gedreht: Ein Klöppel rattert an der Schale.
Bus _klingel(KlangZufall z) {
  final p = Float64List(_n(2.0));
  for (final (ab, dauer) in const [(0.02, 0.42), (0.78, 0.55)]) {
    for (var t = ab; t < ab + dauer; t += 0.046 + 0.006 * z.naechste()) {
      final a = 0.16 * (0.7 + 0.3 * z.naechste());
      _stoss(p, z, t, a, 0.0012, Filter.band(4600, q: 0.8));
      _moden(p, z, t, a, const [(1870, 0.5, 0.5), (2790, 1, 0.42), (4410, 0.6, 0.26), (6230, 0.35, 0.15), (8350, 0.2, 0.08)]);
    }
  }
  return _raum(p, raum: Raum.neu(0.9, vor: 0.01, dumpf: 0.5, samen: 941), hall: 0.35, nach: 0.9);
}

/// Der Gong ruft zum Dinner: weicher Schlägel, die hohen Töne blühen erst auf.
Bus _gong(KlangZufall z) {
  final p = Float64List(_n(3.6));
  _stoss(p, z, 0.01, 0.35, 0.012, Filter.tief(420));
  _moden(p, z, 0.01, 0.34, const [(104, 0.9, 5.5), (156, 1, 5.2), (207, 0.7, 4.6), (283, 0.6, 4.0), (342, 0.45, 3.6)]);
  for (final (f, g, t60) in const [(437.0, 0.4, 3.0), (551.0, 0.34, 2.6), (688.0, 0.26, 2.2), (873.0, 0.22, 1.9), (1108.0, 0.16, 1.6), (1490.0, 0.12, 1.2), (2060.0, 0.07, 0.9)]) {
    final w = zweiPi * f * (0.99 + 0.02 * z.naechste()) / musikRate, auf = 0.05 + f / 9000;
    for (var i = 0; i < p.length; i++) {
      final s = i / musikRate;
      p[i] += 0.3 * g * (1 - math.exp(-s / auf)) * math.pow(10, -3 * s / t60) * math.sin(w * i * (1 + 0.0004 * math.sin(5 * s)));
    }
  }
  // Jemand legt die Hand daran, ehe er von selbst verklingt.
  for (var i = 0; i < p.length; i++) {
    p[i] *= weich((3.6 - i / musikRate) / 2.2);
  }
  return _raum(p, raum: Raum.saal(), hall: 0.25, nach: 1.2);
}

/// Eine Gabel klopft ans Wasserglas: Jemand möchte etwas sagen.
Bus _glas(KlangZufall z) {
  final p = Float64List(_n(1.5));
  for (final (ab, a) in const [(0.02, 0.8), (0.24, 1.0), (0.46, 0.9)]) {
    _stoss(p, z, ab, 0.12 * a, 0.001, Filter.hoch(5200));
    _moden(p, z, ab, 0.26 * a, const [(1640, 1, 0.7), (3890, 0.45, 0.35), (6720, 0.28, 0.2), (9800, 0.14, 0.1)]);
  }
  return _raum(p, raum: Raum.neu(0.8, vor: 0.009, dumpf: 0.5, samen: 942), hall: 0.28, nach: 0.7);
}

/// Eine kleine Schere arbeitet: drei Schnitte durch Papier.
Bus _schere(KlangZufall z) {
  final p = Float64List(_n(1.2));
  for (final (ab, dauer) in const [(0.02, 0.17), (0.34, 0.15), (0.64, 0.24)]) {
    final papier = Filter.band(3400, q: 0.7), stahl = Filter.band(7600, q: 1.4);
    for (var i = 0; i < _n(dauer); i++) {
      final s = i / musikRate, h = weich(s / 0.03) * weich((dauer - s) / 0.012), w = z.rauschen();
      // Fasern reißen einzeln, darum knistert es.
      p[_n(ab) + i] += h * (0.20 * papier.schritt(w) * (z.naechste() < 0.05 ? 3.0 : 1) + 0.16 * stahl.schritt(w));
    }
    _stoss(p, z, ab + dauer, 0.5, 0.0012, Filter.band(5200, q: 0.9));
    _moden(p, z, ab + dauer, 0.12, const [(3120, 1, 0.09), (5260, 0.7, 0.06), (8140, 0.4, 0.04)]);
  }
  return _raum(p, raum: Raum.neu(0.4, vor: 0.005, dumpf: 0.5, samen: 943), hall: 0.18, nach: 0.4);
}

/// Ein Zahlenschloss gibt nach, der Deckel springt auf.
Bus _klick(KlangZufall z) {
  final p = Float64List(_n(0.7));
  _stoss(p, z, 0.02, 0.5, 0.0015, Filter.band(2900, q: 0.8));
  _moden(p, z, 0.02, 0.22, const [(1480, 1, 0.06), (2870, 0.8, 0.04), (4930, 0.5, 0.03)]);
  _stoss(p, z, 0.11, 0.7, 0.0022, Filter.band(1900, q: 0.8));
  _moden(p, z, 0.11, 0.3, const [(940, 1, 0.09), (2210, 0.7, 0.06), (3650, 0.4, 0.04)]);
  // Der Deckel schlägt an.
  _stoss(p, z, 0.27, 0.35, 0.006, Filter.band(620, q: 0.8));
  _moden(p, z, 0.27, 0.16, const [(310, 1, 0.09), (590, 0.7, 0.06), (1130, 0.4, 0.04)]);
  return _raum(p, raum: Raum.neu(0.5, vor: 0.006, dumpf: 0.55, samen: 944), hall: 0.22, nach: 0.5);
}

/// Glas oder Porzellan stößt leise an.
Bus _klirren(KlangZufall z) {
  final p = Float64List(_n(0.9));
  for (final (ab, a, h) in const [(0.02, 1.0, 1.0), (0.13, 0.5, 1.07), (0.21, 0.28, 0.96)]) {
    _stoss(p, z, ab, 0.14 * a, 0.0008, Filter.hoch(5600));
    _moden(p, z, ab, 0.24 * a, [(2310 * h, 1, 0.26), (3740 * h, 0.7, 0.18), (5980 * h, 0.45, 0.11), (8640 * h, 0.22, 0.06)]);
  }
  return _raum(p, raum: Raum.neu(0.6, vor: 0.008, dumpf: 0.5, samen: 945), hall: 0.24, nach: 0.5);
}

// Mund auf, Mund rund: die ersten vier Formanten einer hohen Frauenstimme,
// Frequenz und Stärke.
const _vokale = {
  'a': [(860.0, 1.0), (1420.0, 0.5), (2900.0, 0.3), (3900.0, 0.12)],
  'o': [(520.0, 1.0), (960.0, 0.34), (2750.0, 0.14), (3700.0, 0.06)],
  'u': [(400.0, 1.0), (820.0, 0.2), (2650.0, 0.08), (3500.0, 0.04)],
  'e': [(560.0, 1.0), (1980.0, 0.34), (2800.0, 0.24), (3900.0, 0.1)],
  'i': [(340.0, 1.0), (2450.0, 0.3), (3100.0, 0.22), (3900.0, 0.1)],
  // Lippen zu: M und N.
  'm': [(270.0, 0.9), (1000.0, 0.06), (2200.0, 0.03), (3400.0, 0.01)],
};

/// Jemand singt im Nebenraum, ohne Worte: Noten als (Midi, Schläge, Vokal).
/// Eine einzelne Stimme mit Schleifern zwischen den Tönen und einem Vibrato,
/// das erst auf langen Tönen aufgeht. Tür und Halle nehmen den Rest. Ein leerer
/// Vokal ist eine Pause.
/// [tuer] ist die Grenze, ab der Wände die Höhen schlucken.
Bus _singt(KlangZufall z, List<(int, double, String)> noten, double schlag, {double tuer = 2100}) =>
    _raum(_stimme(z, noten, schlag, tuer: tuer), raum: Raum.neu(2.6, vor: 0.03, dumpf: 0.62, samen: 946), hall: 0.85, nach: 2.2);

/// Dieselbe Stimme aus der Nähe, ohne Raum.
Float64List _stimme(KlangZufall z, List<(int, double, String)> noten, double schlag, {double tuer = 2100}) {
  final laenge = noten.fold(0.0, (s, n) => s + n.$2) * schlag;
  final p = Float64List(_n(laenge + 0.5));
  final fil = [for (var k = 0; k < 4; k++) Filter.band(_vokale['a']![k].$1, q: 6.0 + 2 * k)];
  final hauch = Filter.band(2400, q: 0.7), kehle = Filter.tief(1500, q: 0.5), wand = Wanderer(z, 3), dumpf = Filter.tief(tuer, q: 0.6);
  final form = [for (final (f, a) in _vokale[noten.first.$3]!) [f, a]];
  var ph = 0.0, hoehe = noten.first.$1 - 1.5, ab = 0.0, laut = 0.0;
  for (final (nr, (midi, schlaege, vokal)) in noten.indexed) {
    final dauer = schlaege * schlag, letzte = nr == noten.length - 1, i0 = _n(ab), n = letzte ? p.length - i0 : _n(dauer);
    for (var i = 0; i < n && i0 + i < p.length; i++) {
      final s = i / musikRate;
      // Schleifer von unten, dann steht der Ton.
      hoehe += (midi - hoehe) * (1 - math.exp(-1 / (0.035 * musikRate)));
      final vib = 0.42 * weich((s - 0.28) / 0.5) * math.sin(zweiPi * 5.4 * (ab + s) + 0.6 * wand.schritt());
      final f0 = 440 * math.pow(2, (hoehe + vib + 0.05 * wand.schritt() - 69) / 12);
      // Ein weiches L trennt die Töne; der letzte verklingt.
      final ziel = vokal.isEmpty || (letzte && s > dauer - 0.25) ? 0.0 : (s < 0.05 && nr > 0 ? 0.35 : 0.8 + 0.2 * math.sin(math.pi * math.min(1, s / dauer)));
      laut += (ziel - laut) * (1 - math.exp(-1 / ((letzte && s > dauer - 0.25 ? 0.14 : 0.03) * musikRate)));
      if (i % 32 == 0) {
        final zug = 1 - math.exp(-32 / (0.05 * musikRate));
        for (var k = 0; k < 4; k++) {
          final (f, a) = (_vokale[vokal] ?? _vokale['m'])![k];
          form[k][0] += ((k == 0 ? math.max(f, f0 * 1.02) : f) - form[k][0]) * zug;
          form[k][1] += (a - form[k][1]) * zug;
          fil[k].stimme(Filter.band(form[k][0], q: 6.0 + 2 * k));
        }
      }
      ph += f0 / musikRate;
      if (ph >= 1) ph -= 1;
      // Stimmlippen: Die Hälfte der Zeit offen, dann schlagen sie zu.
      final offen = ph < 0.56 ? math.pow(math.sin(math.pi * ph / 0.56), 2) * (1 - 0.35 * ph) : 0.0;
      final q = kehle.schritt(offen - 0.24 + z.rauschen() * 0.02 * offen);
      var x = 0.2 * q;
      for (var k = 0; k < 4; k++) {
        x += fil[k].schritt(q) * form[k][1];
      }
      p[i0 + i] = dumpf.schritt((x + hauch.schritt(z.rauschen()) * 0.02) * laut);
    }
    ab += dauer;
  }
  return p;
}

/// „Süße Lerche“, vier Takte eines Liedes, wie man es auf der Straße pfeift.
/// D-Dur passt zu h-Moll, der Musik von Ravensmoor.
const _suesseLerche = [(66, 1.0, 'a'), (67, 1.0, 'o'), (69, 1.0, 'a'), (74, 2.0, 'o'), (73, 1.0, 'a'), (71, 2.0, 'e'), (67, 1.0, 'o'), (69, 3.0, 'u')];

/// Nachts im Salon singt jemand.
Bus _gesang(KlangZufall z) => _singt(z, _suesseLerche, 0.5);

/// Dieselben Töne auf dem Klavier, mit einem Finger und sehr langsam.
Bus _lerche(KlangZufall z) {
  const schlag = 0.62;
  final b = Bus(_n(9.4), ring: false);
  var t = 0.03;
  for (final (i, (midi, schlaege, _)) in _suesseLerche.indexed) {
    b.mische(filzklavier(440 * math.pow(2, (midi - 69) / 12).toDouble(), schlaege * schlag * 1.05, 0.5 + 0.12 * z.naechste() - (i == 7 ? 0.1 : 0), z), _n(t));
    // Vor dem hohen Ton sucht der Finger kurz.
    t += schlaege * schlag + (i == 2 ? 0.22 : 0.03 * z.naechste());
  }
  b.addiere(Raum.neu(1.6, vor: 0.015, dumpf: 0.6, samen: 948).hall(b), 0.4);
  return b..blende(ein: 0.001, aus: 0.8);
}

/// Dasselbe Lied steigt auf den hohen Ton und bleibt dort.
Bus _gesangHoch(KlangZufall z) => _singt(z, const [(69, 1, 'a'), (71, 1, 'o'), (73, 1, 'a'), (74, 2, 'o'), (76, 1, 'a'), (78, 7, 'a')], 0.46);

/// Jemand singt bei der Arbeit, draußen vor dem Haus: ein Kehrreim im
/// Dreiertakt, tief, vergnügt und nicht ganz sauber.
Bus _kuechenlied(KlangZufall z) => _singt(z, const [(57, 1, 'a'), (62, 1, 'a'), (62, 0.5, 'o'), (64, 0.5, 'a'), (66, 1, 'a'), (62, 1, 'o'), (64, 1, 'e'), (61, 1, 'o'), (57, 1, 'a'), (59, 0.5, 'a'), (61, 0.5, 'o'), (62, 3, 'a')], 0.34, tuer: 950);

/// Im Keller fallen drei Tropfen in eine Pfütze.
Bus _tropfen(KlangZufall z) {
  final p = Float64List(_n(2.9));
  for (final (ab, f, a) in const [(0.05, 1050.0, 0.3), (1.22, 1240.0, 0.2), (2.31, 980.0, 0.27)]) {
    // Erst das Platschen, dann die Luftblase, die beim Zuschnappen höher wird.
    _stoss(p, z, ab, 0.05 * a, 0.002, Filter.hoch(3000));
    var ph = 0.0;
    for (var i = 0; i < _n(0.12); i++) {
      final s = i / musikRate;
      ph += f * (1 + 2.4 * s) / musikRate;
      p[_n(ab + 0.035) + i] += a * math.sin(zweiPi * ph) * math.min(1, s / 0.002) * math.exp(-s / 0.022);
    }
  }
  return _raum(p, raum: Raum.neu(2.2, vor: 0.02, dumpf: 0.35, samen: 957), hall: 0.6, nach: 1.6);
}

/// Das Pausenzeichen der Tannenhöhe: vier Töne, langsam wie eine Spieluhr. Wer
/// sie als Buchstaben liest, bestellt ein Getränk.
const pausenzeichen = [72, 81, 77, 76];

Bus _vierToene(KlangZufall z, double schlag, double ab, double nach) {
  final b = Bus(_n(ab + 4 * schlag + nach), ring: false);
  for (final (i, midi) in pausenzeichen.indexed) {
    final f = 440 * math.pow(2, (midi - 69) / 12).toDouble(), t = ab + i * schlag + 0.012 * z.naechste();
    b
      ..mische(spieluhr(f, 2.4, 0.62 - 0.04 * i, z), _n(t), lage: 0.12)
      ..mische(celesta(f / 2, 2.6, 0.34, z), _n(t + 0.004), lage: -0.12, g: 0.55);
  }
  return b;
}

Bus _pausenzeichen(KlangZufall z) {
  final b = _vierToene(z, 0.98, 0.02, 2.6);
  b.addiere(Raum.neu(2.4, vor: 0.02, dumpf: 0.45, samen: 958).hall(b), 0.5);
  return b..blende(ein: 0.001, aus: 1.2);
}

/// Dieselben vier Töne von einem Band aus der Pappschachtel: schmal, ein wenig
/// schwankend, mit Rauschen. Danach knackt es.
Bus _pausenband(KlangZufall z) {
  const ende = 5.6;
  final roh = _vierToene(z, 1.02, 0.5, 1.4), p = Float64List(_n(ende));
  final unten = Filter.hoch(260), oben = Filter.tief(4300, q: 0.6), zisch = Filter.band(3600, q: 0.45), wand = Wanderer(z, 0.9);
  var kopf = 0.0;
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate;
    // Das Band läuft an und dann nie ganz gleichmäßig.
    kopf += (1 - 0.5 * math.exp(-s / 0.09)) * (1 + 0.0035 * math.sin(zweiPi * 0.83 * s) + 0.0016 * math.sin(zweiPi * 6.1 * s) + 0.002 * wand.schritt());
    final k = kopf.floor(), r = kopf - k;
    final x = k + 1 < roh.l.length ? (roh.l[k] + roh.r[k]) * (1 - r) + (roh.l[k + 1] + roh.r[k + 1]) * r : 0.0;
    final auf = weich(s / 0.12) * weich((ende - 0.25 - s) / 0.05);
    p[i] = oben.schritt(unten.schritt(x / (1 + 0.6 * x.abs()))) * auf + zisch.schritt(z.rauschen()) * 0.012 * auf;
  }
  _stoss(p, z, 0.03, 0.05, 0.004, Filter.band(900, q: 1.2));
  _stoss(p, z, ende - 0.27, 0.22, 0.003, Filter.band(1500, q: 0.9));
  _stoss(p, z, ende - 0.24, 0.12, 0.012, Filter.band(420, q: 1.4));
  return _raum(p, raum: Raum.neu(0.5, vor: 0.006, dumpf: 0.5, samen: 959), hall: 0.12, nach: 0.4);
}

/// Der Wasserkessel in der Teeküche: Erst rauscht er, dann brodelt er, und
/// zuletzt fängt er zu singen an.
Bus _kessel(KlangZufall z) {
  const ende = 3.4;
  final p = Float64List(_n(ende));
  final rausch = Filter.band(1900, q: 0.6), tief = Filter.band(420, q: 0.8), luft = Filter.band(2300, q: 5), wand = Wanderer(z, 7);
  var ph = 0.0;
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate, x = s / ende, w = wand.schritt();
    final auf = weich(s / 0.5) * weich((ende - s) / 0.5), pfiff = weich((s - 1.3) / 1.6);
    ph += (1980 + 190 * pfiff + 9 * w) / musikRate;
    final n = z.rauschen();
    p[i] = auf * (rausch.schritt(n) * (0.05 + 0.03 * x) + tief.schritt(n) * 0.09 * (0.7 + 0.3 * w) + pfiff * (0.05 * math.sin(zweiPi * ph) + 0.018 * math.sin(2 * zweiPi * ph) + 0.12 * luft.schritt(n)));
  }
  for (var k = 0; k < 34; k++) {
    final t = 0.3 + 2.6 * z.naechste(), f = 300 + 500 * z.naechste();
    _moden(p, z, t, 0.03 + 0.03 * z.naechste(), [(f, 1, 0.03), (f * 1.9, 0.4, 0.02)]);
  }
  return _raum(p, raum: Raum.neu(0.7, vor: 0.006, dumpf: 0.5, samen: 961), hall: 0.35, nach: 0.5);
}

/// Hinter dem Holz fällt etwas Schweres um: ein Gegengewicht, das sechzig Jahre
/// gestanden hat. Es kippt, schlägt auf und wackelt nach.
Bus _schwer(KlangZufall z) {
  final p = Float64List(_n(1.5));
  _stoss(p, z, 0.02, 0.1, 0.01, Filter.band(1300, q: 1.2));
  for (final (ab, a) in const [(0.34, 1.0), (0.62, 0.36), (0.76, 0.2), (0.85, 0.12)]) {
    _moden(p, z, ab, 0.5 * a, const [(62, 1, 0.24), (97, 0.7, 0.18), (168, 0.5, 0.12), (291, 0.28, 0.09), (540, 0.14, 0.05), (1240, 0.05, 0.12)]);
    _stoss(p, z, ab, 0.4 * a, 0.012, Filter.tief(520, q: 0.7));
  }
  return _raum(p, raum: Raum.neu(1.1, vor: 0.008, dumpf: 0.7, samen: 962), hall: 0.4, nach: 0.9);
}

/// Eine Straßenbahn fährt an der Telefonzelle vorbei: Surren, Räder auf den
/// Schienenstößen und zweimal die Glocke.
Bus _tram(KlangZufall z) {
  const ende = 4.2;
  final p = Float64List(_n(ende));
  final rollen = Filter.tief(190, q: 0.7), schleifen = Filter.band(1450, q: 1.1), wand = Wanderer(z, 3);
  var ph = 0.0;
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate, nah = math.exp(-math.pow((s - 2.2) / 1.15, 2)), n = z.rauschen();
    // Der Motor sinkt ein wenig, sobald der Wagen vorbei ist.
    ph += (212 - 14 * weich((s - 1.7) / 1.0) + 2 * wand.schritt()) / musikRate;
    p[i] = weich(s / 0.4) * weich((ende - s) / 0.8) * (0.25 + 0.75 * nah) * (rollen.schritt(n) * 0.9 + schleifen.schritt(n) * 0.045 + 0.022 * math.sin(zweiPi * ph) + 0.014 * math.sin(3 * zweiPi * ph) + 0.007 * math.sin(6 * zweiPi * ph));
  }
  for (var t = 0.75; t < 3.6; t += 0.62) {
    for (final d in const [0.0, 0.115]) {
      _moden(p, z, t + d, 0.09 * (0.25 + 0.75 * math.exp(-math.pow((t - 2.2) / 1.15, 2))), const [(84, 1, 0.09), (173, 0.6, 0.06), (610, 0.12, 0.03)]);
    }
  }
  for (final (ab, a) in const [(1.05, 0.05), (1.33, 0.065)]) {
    _moden(p, z, ab, a, const [(1130, 1, 0.8), (1143, 0.4, 0.7), (2710, 0.7, 0.45), (4420, 0.35, 0.22)]);
  }
  final hoch = Filter.hoch(120);
  for (var i = 0; i < p.length; i++) {
    p[i] = hoch.schritt(p[i]);
  }
  return _raum(p, raum: Raum.neu(1.3, vor: 0.02, dumpf: 0.6, samen: 963), hall: 0.35, nach: 0.8);
}

/// Ein Ruderboot im Nebel: Die Dolle knarrt, das Blatt taucht ein, dann läuft
/// das Wasser ab. Dreimal, ohne Eile.
Bus _ruder(KlangZufall z) {
  final p = Float64List(_n(6.2));
  final glucks = Filter.band(560, q: 1.3), zisch = Filter.band(1900, q: 0.7);
  for (var k = 0; k < 3; k++) {
    final ab = 0.1 + 1.95 * k;
    for (var j = 0; j < 9; j++) {
      _moden(p, z, ab + 0.045 * j * (1 + 0.3 * z.naechste()), 0.05 * math.sin(math.pi * (j + 1) / 10), const [(330, 1, 0.04), (905, 0.5, 0.025), (1720, 0.2, 0.015)]);
    }
    final i0 = _n(ab + 0.34), m = _n(1.25);
    for (var i = 0; i < m && i0 + i < p.length; i++) {
      final s = i / musikRate, n = z.rauschen();
      p[i0 + i] += glucks.schritt(n) * 0.55 * weich(s / 0.05) * math.exp(-s / 0.19) + zisch.schritt(n) * 0.13 * weich((s - 0.08) / 0.3) * math.exp(-math.max(0, s - 0.35) / 0.28);
    }
    for (var j = 0; j < 7; j++) {
      final t = ab + 0.95 + 0.75 * z.naechste(), f = 900 + 900 * z.naechste();
      _moden(p, z, t, 0.045 * z.naechste(), [(f, 1, 0.03), (f * 1.6, 0.4, 0.02)]);
    }
  }
  return _raum(p, raum: Raum.neu(0.9, vor: 0.02, dumpf: 0.7, samen: 964), hall: 0.25, nach: 0.6);
}

/// Zwei Pferde vor einer Kutsche, im Trab über die Straße: Sie kommen heran.
Bus _hufe(KlangZufall z) {
  const ende = 4.4;
  final p = Float64List(_n(ende));
  final kies = Filter.band(1300, q: 0.7), rad = Filter.tief(240, q: 0.7), wand = Wanderer(z, 9);
  double nah(double t) => 0.16 + 0.84 * math.pow(weich(t / (ende - 0.6)), 1.4);
  for (final (versatz, ton, laut) in const [(0.0, 1.0, 1.0), (0.137, 1.12, 0.72)]) {
    for (var t = 0.06 + versatz, k = 0; t < ende - 0.35; t += 0.292 + 0.012 * z.naechste(), k++) {
      final a = 0.3 * laut * nah(t) * (k.isEven ? 1 : 0.8);
      _moden(p, z, t, a, [(690 * ton, 1, 0.035), (1130 * ton, 0.65, 0.026), (1980 * ton, 0.25, 0.016), (150, 0.6, 0.05)]);
      _stoss(p, z, t, 0.25 * a, 0.008, Filter.band(2600, q: 0.6));
    }
  }
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate, n = z.rauschen();
    p[i] += nah(s) * weich((ende - s) / 0.35) * (kies.schritt(n) * 0.05 * (0.7 + 0.3 * wand.schritt()) + rad.schritt(n) * 0.35);
  }
  return _raum(p, raum: Raum.neu(0.8, vor: 0.018, dumpf: 0.65, samen: 965), hall: 0.2, nach: 0.6);
}

/// Papier im Ofen: Es fängt Feuer, zieht kurz durch und knistert.
Bus _ofen(KlangZufall z) {
  const ende = 4.0;
  final p = Float64List(_n(ende));
  final zug = Filter.tief(330, q: 0.7), hell = Filter.band(1500, q: 0.6), wand = Wanderer(z, 11);
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate, n = z.rauschen(), h = weich(s / 0.7) * math.exp(-math.max(0, s - 1.4) / 1.0) * weich((ende - s) / 0.6);
    p[i] = h * (0.65 + 0.35 * wand.schritt()) * (zug.schritt(n) * 0.75 + hell.schritt(n) * 0.09);
  }
  for (var k = 0; k < 60; k++) {
    final t = 0.2 + 3.5 * math.pow(z.naechste(), 1.2), f = 1800 + 4200 * z.naechste();
    _moden(p, z, t, 0.24 * math.pow(z.naechste(), 3), [(f, 1, 0.008), (f * 0.6, 0.5, 0.012)]);
  }
  return _raum(p, raum: Raum.neu(0.6, vor: 0.006, dumpf: 0.6, samen: 966), hall: 0.3, nach: 0.5);
}

/// Ein Lieferwagen im Hof: Er tuckert heran, stottert aus, die Tür fällt zu.
Bus _motor(KlangZufall z) {
  const aus = 2.7;
  final p = Float64List(_n(4.6));
  final bauch = Filter.band(88, q: 1.6), kasten = Filter.band(215, q: 1.2), blech = Filter.band(520, q: 1.4), wand = Wanderer(z, 3);
  var ph = 0.0, zylinder = 0, druck = 0.0, schlag = 1.0;
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate;
    // Vier Zylinder, einer davon müde. Nach dem Abstellen dreht er noch ein paar Mal nach.
    final dreht = s < aus ? 25.0 + 7 * math.exp(-s / 0.5) + 0.8 * wand.schritt() : 25.0 * math.exp(-(s - aus) / 0.35);
    if ((ph += dreht / musikRate) >= 1 && dreht > 5) {
      ph -= 1;
      zylinder = (zylinder + 1) % 4;
      schlag = (zylinder == 2 ? 0.6 : 1.0) * (0.85 + 0.3 * z.naechste());
      druck = schlag;
    }
    druck *= math.exp(-1 / (musikRate * 0.006));
    final n = druck * (0.7 + 0.5 * z.rauschen()), nah = 0.25 + 0.75 * weich(s / 1.9);
    p[i] = nah * weich(s / 0.25) * (bauch.schritt(n) * 1.5 + kasten.schritt(n) * 0.8 + blech.schritt(n) * 0.28 * nah);
  }
  _moden(p, z, 3.45, 0.05, const [(1240, 1, 0.02), (2650, 0.6, 0.015)]);
  _stoss(p, z, 3.95, 0.5, 0.03, Filter.band(260, q: 0.7));
  _moden(p, z, 3.95, 0.34, const [(74, 1, 0.11), (132, 0.8, 0.08), (318, 0.4, 0.05), (790, 0.14, 0.04)]);
  return _raum(p, raum: Raum.neu(0.9, vor: 0.03, dumpf: 0.65, samen: 967), hall: 0.3, nach: 0.7);
}

/// Jemand pfeift die Melodie vom Nachtradio, gut gelaunt und nicht ganz genau.
Bus _pfeifen(KlangZufall z) =>
    _raum(_gepfiffen(z, const [(74, 0.5), (77, 0.5), (85, 1.0), (81, 1.0), (82, 0.5), (79, 0.5), (76, 1.0), (74, 2.2)], 0.46), raum: Raum.neu(1.4, vor: 0.035, dumpf: 0.55, samen: 968), hall: 0.4, nach: 1.2);

/// Jemand pfeift [weise], eine Oktave höher als notiert: (Midi, Schläge).
Float64List _gepfiffen(KlangZufall z, List<(int, double)> weise, double schlag) {
  final p = Float64List(_n(schlag * weise.fold(0.0, (a, t) => a + t.$2) + 0.2));
  final hauch = Filter.band(1700, q: 3), wand = Wanderer(z, 5);
  var ab = 0.05, ph = 0.0, hoch = weise.first.$1 + 11.6;
  for (final (ton, laenge) in weise) {
    final n = _n(laenge * schlag), i0 = _n(ab), ziel = ton + 12 + 0.14 * z.rauschen(), lang = laenge * schlag;
    for (var i = 0; i < n && i0 + i < p.length; i++) {
      final s = i / musikRate;
      hoch += (ziel - hoch) * (1 - math.exp(-1 / (musikRate * 0.022)));
      final f = frequenz(hoch + 0.09 * wand.schritt() + 0.22 * weich((s - 0.25) / 0.3) * math.sin(zweiPi * 5.6 * s));
      if (i % 64 == 0) {
        hauch.stimme(Filter.band(f, q: 3));
      }
      ph += zweiPi * f / musikRate;
      final h = (0.35 + 0.65 * weich(s / 0.03)) * (0.25 + 0.75 * weich((lang - s) / 0.05)) * (laenge > 2 ? math.exp(-math.max(0, s - 0.55) / 0.3) : 1);
      p[i0 + i] += h * (0.3 * math.sin(ph) + 0.012 * math.sin(2 * ph) + 0.05 * hauch.schritt(z.rauschen()));
    }
    ab += lang;
  }
  return p;
}

/// Ein Regenschirm springt auf: Der Schieber rastet ein, der Stoff schlägt an.
Bus _schirm(KlangZufall z) {
  final p = Float64List(_n(1.0));
  final stoff = Filter.band(420, q: 0.6), seide = Filter.band(2300, q: 0.5);
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate, n = z.rauschen();
    // Erst gleitet der Schieber, dann bläht sich das Dach.
    final gleitet = weich(s / 0.09) * weich((0.24 - s) / 0.05), schlaegt = s < 0.2 ? 0.0 : weich((s - 0.2) / 0.02) * math.exp(-(s - 0.2) / 0.075);
    p[i] = seide.schritt(n) * (0.08 * gleitet + 0.3 * schlaegt) + stoff.schritt(n) * 0.95 * schlaegt;
  }
  _moden(p, z, 0.215, 0.4, const [(96, 1, 0.07), (168, 0.6, 0.05)]);
  _moden(p, z, 0.24, 0.12, const [(2380, 1, 0.03), (3910, 0.7, 0.025), (6150, 0.3, 0.015)]);
  // Der Stoff zittert nach.
  for (var k = 0; k < 6; k++) {
    _stoss(p, z, 0.36 + 0.055 * k, 0.09 * math.exp(-k / 2.2), 0.012, Filter.band(900, q: 0.8));
  }
  return _raum(p, raum: Raum.neu(2.1, vor: 0.016, dumpf: 0.45, samen: 969), hall: 0.45, nach: 1.7);
}

/// Sand läuft aus einem Spalt: erst ein paar Körner, dann ein feiner Faden,
/// der auf Papier fällt und nicht aufhört.
Bus _sand(KlangZufall z) {
  const ende = 5.2;
  final p = Float64List(_n(ende));
  final faden = Filter.band(5200, q: 0.6), haufen = Filter.band(1900, q: 0.8), wand = Wanderer(z, 7);
  double fluss(double s) => math.pow(weich((s - 0.5) / 1.8), 1.5) * weich((ende - s) / 1.4);
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate, n = z.rauschen(), h = fluss(s) * (0.7 + 0.3 * wand.schritt());
    p[i] = h * (0.16 * faden.schritt(n) + 0.07 * haufen.schritt(n));
  }
  for (var t = 0.05; t < ende - 0.5; t += 0.16 * math.exp(-1.1 * math.min(t, 2.6)) * (0.3 + 1.4 * z.naechste())) {
    final f = 2600 + 5200 * z.naechste();
    _moden(p, z, t, 0.11 * (0.2 + 0.8 * math.pow(z.naechste(), 2)) * weich((ende - t) / 1.4), [(f, 1, 0.004), (f * 0.47, 0.4, 0.006)]);
  }
  return _raum(p, raum: Raum.neu(0.5, vor: 0.005, dumpf: 0.55, samen: 970), hall: 0.18, nach: 0.4);
}

/// Der Kochlöffel im Topf: drei Runden durch dicke Suppe, einmal abgeklopft.
Bus _ruehren(KlangZufall z) {
  final p = Float64List(_n(3.9));
  final boden = Filter.band(640, q: 1.1), suppe = Filter.band(300, q: 1.4), wand = Wanderer(z, 10);
  for (var i = 0; i < _n(3.05); i++) {
    final s = i / musikRate, n = z.rauschen(), runde = math.sin(zweiPi * (s / 0.98) - 0.6), h = weich(s / 0.2) * weich((3.0 - s) / 0.25);
    p[i] = h * (boden.schritt(n) * 0.2 * (0.25 + 0.75 * math.max(0, runde)) * (0.6 + 0.4 * wand.schritt()) + suppe.schritt(n) * 0.26 * (0.5 - 0.5 * runde));
  }
  for (var k = 0; k < 3; k++) {
    // Einmal je Runde streift der Löffel den Rand, dazu eine Blase.
    _moden(p, z, 0.42 + 0.98 * k, 0.07, const [(870, 1, 0.12), (1930, 0.45, 0.09), (3240, 0.2, 0.05), (240, 0.8, 0.03)]);
    final f = 260 + 160 * z.naechste();
    _moden(p, z, 0.8 + 0.9 * k + 0.2 * z.naechste(), 0.13, [(f, 1, 0.035), (f * 1.35, 0.6, 0.025)]);
  }
  for (final (t, a) in const [(3.22, 0.2), (3.4, 0.24)]) {
    _moden(p, z, t, a, const [(410, 0.9, 0.03), (905, 1, 0.16), (1985, 0.5, 0.12), (3300, 0.22, 0.07)]);
  }
  return _raum(p, raum: Raum.neu(0.6, vor: 0.006, dumpf: 0.55, samen: 971), hall: 0.25, nach: 0.5);
}

/// Die Tischglocke im Speisesaal, kräftig geschüttelt.
Bus _tischglocke(KlangZufall z) {
  final p = Float64List(_n(2.0));
  var t = 0.02;
  for (var k = 0; k < 7; k++) {
    final a = (k.isEven ? 1.0 : 0.72) * (0.85 + 0.15 * z.naechste());
    _stoss(p, z, t, 0.1 * a, 0.001, Filter.hoch(4000));
    _moden(p, z, t, 0.2 * a, const [(1318, 0.55, 1.3), (1326, 0.3, 1.2), (2690, 1, 0.9), (4380, 0.6, 0.55), (6450, 0.35, 0.32), (8900, 0.16, 0.18)]);
    t += 0.118 + 0.014 * z.naechste();
  }
  return _raum(p, raum: Raum.neu(1.5, vor: 0.012, dumpf: 0.5, samen: 947), hall: 0.32, nach: 1.2);
}

/// Ein Gespenst vom Band: Es heult hoch hinauf und sinkt zitternd zurück, und
/// das Gewölbe heult mit. Wer genau hinhört, hört einen Mann mit viel Freude.
Bus _geist(KlangZufall z) {
  final p = Float64List(_n(2.7));
  final fil = [Filter.band(620, q: 5), Filter.band(1080, q: 7), Filter.band(2700, q: 9)];
  final wand = Wanderer(z, 4), luft = Filter.band(1500, q: 0.8);
  var ph = 0.0;
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate, x = s / 2.7;
    final hoch = 24.0 * math.pow(math.sin(math.pi * math.pow(x, 0.62)), 1.2);
    final f0 = 185 * math.pow(2, (hoch + (0.25 + 0.75 * x) * math.sin(zweiPi * (5.2 + 2 * x) * s) + 0.3 * wand.schritt()) / 12);
    if (i % 64 == 0) {
      final auf = math.sin(math.pi * x);
      fil[0].stimme(Filter.band(math.max(380 + 460 * auf, f0.toDouble()), q: 5));
      fil[1].stimme(Filter.band(760 + 620 * auf, q: 7));
    }
    ph += f0 / musikRate;
    if (ph >= 1) ph -= 1;
    final q = 1 - 2 * ph, h = weich(s / 0.12) * weich((2.7 - s) / 0.7) * (0.75 + 0.25 * math.sin(math.pi * x));
    p[i] = h * (0.1 * q + fil[0].schritt(q) + 0.5 * fil[1].schritt(q) + 0.16 * fil[2].schritt(q) + 0.12 * luft.schritt(z.rauschen()));
  }
  // Aus einer kleinen Box in der Nische.
  Filter.hoch(230).lauf(p);
  return _raum(p, raum: Raum.neu(2.8, vor: 0.02, dumpf: 0.45, samen: 951), hall: 0.55, nach: 2.0);
}

/// Eine Nachricht kommt an: zwei weiche Töne.
Bus _handy(KlangZufall z) {
  final p = Float64List(_n(0.8));
  _moden(p, z, 0.01, 0.3, const [(1318.5, 1, 0.32), (2637, 0.3, 0.16), (3955, 0.1, 0.08)]);
  _moden(p, z, 0.13, 0.34, const [(1975.5, 1, 0.5), (3951, 0.24, 0.2), (5926, 0.06, 0.1)]);
  return _raum(p, raum: Raum.neu(0.4, vor: 0.005, dumpf: 0.5, samen: 952), hall: 0.15, nach: 0.3);
}

/// Der Anrufbeantworter hört jetzt zu.
Bus _piep(KlangZufall z) {
  final p = Float64List(_n(0.75));
  final hoerer = Filter.band(1500, q: 0.5);
  for (var i = 0; i < _n(0.6); i++) {
    final s = i / musikRate, w = zweiPi * 980 * s;
    p[i] = hoerer.schritt((math.sin(w) + 0.22 * math.sin(3 * w) + 0.02 * z.rauschen()) * weich(s / 0.006) * weich((0.6 - s) / 0.01));
  }
  return _raum(p, raum: Raum.neu(0.3, vor: 0.004, dumpf: 0.5, samen: 953), hall: 0.1, nach: 0.2);
}

/// Regen gegen ein Fenster, oder trockene Erbsen in einem Sieb. Wer das eine
/// hören will, hört es.
Bus _regen(KlangZufall z) {
  const ende = 3.8;
  final p = Float64List(_n(ende));
  final rausch = Filter.band(3600, q: 0.5), wand = Wanderer(z, 3);
  // Das Sieb kippt langsam hin und her: Der Schauer schwillt an und ab.
  double guss(double s) => weich(s / 0.5) * weich((ende - s) / 0.7) * (0.62 + 0.38 * math.sin(zweiPi * s / 1.9 - 1));
  for (var i = 0; i < p.length; i++) {
    p[i] = 0.09 * guss(i / musikRate) * (0.8 + 0.2 * wand.schritt()) * rausch.schritt(z.rauschen());
  }
  for (var k = 0; k < 620; k++) {
    final t = (ende - 0.2) * z.naechste(), f = 1500 + 3300 * z.naechste();
    _moden(p, z, t, 0.16 * guss(t) * math.pow(z.naechste(), 2.2), [(f, 1, 0.007), (f * 0.42, 0.7, 0.012), (f * 1.9, 0.3, 0.004)]);
  }
  return _raum(p, raum: Raum.neu(0.6, vor: 0.006, dumpf: 0.5, samen: 972), hall: 0.18, nach: 0.4);
}

/// Ein Vogel fliegt auf: acht Flügelschläge, erst schwer, dann schnell und fort.
/// Zwei Lederhandschuhe können das auch.
Bus _fluegel(KlangZufall z) {
  final p = Float64List(_n(1.9));
  final luft = Filter.band(520, q: 0.7), feder = Filter.band(2100, q: 0.6);
  var t = 0.05;
  for (var k = 0; k < 11; k++) {
    final a = (k == 0 ? 1.0 : 0.85) * math.exp(-math.max(0, k - 4) / 3.2), i0 = _n(t), m = _n(0.075);
    for (var i = 0; i < m && i0 + i < p.length; i++) {
      final x = i / m, n = z.rauschen(), h = math.pow(math.sin(math.pi * math.pow(x, 0.6)), 2);
      p[i0 + i] += a * h * (luft.schritt(n) * 0.9 + feder.schritt(n) * 0.35);
    }
    _moden(p, z, t + 0.03, 0.12 * a, const [(118, 1, 0.03), (240, 0.6, 0.02)]);
    t += 0.17 - 0.007 * math.min(k, 9) + 0.012 * z.naechste();
  }
  return _raum(p, raum: Raum.neu(1.1, vor: 0.012, dumpf: 0.55, samen: 973), hall: 0.3, nach: 0.9);
}

/// Schritte im tiefen Schnee, oder ein Beutel Stärkemehl in der Faust.
Bus _schneeschritte(KlangZufall z) {
  final p = Float64List(_n(3.4));
  for (var k = 0; k < 5; k++) {
    final ab = 0.08 + 0.63 * k + 0.02 * z.naechste();
    for (var j = 0; j < 70; j++) {
      final x = math.pow(z.naechste(), 0.8).toDouble(), t = ab + 0.3 * x, f = 900 + 2300 * z.naechste();
      _moden(p, z, t, 0.1 * math.sin(math.pi * x) * (0.3 + 0.7 * z.naechste()), [(f, 1, 0.006), (f * 1.7, 0.5, 0.004)]);
    }
    _stoss(p, z, ab, 0.16, 0.05, Filter.band(420, q: 0.8));
    _stoss(p, z, ab + 0.17, 0.12, 0.04, Filter.band(700, q: 0.8));
  }
  return _raum(p, raum: Raum.neu(0.5, vor: 0.008, dumpf: 0.7, samen: 974), hall: 0.12, nach: 0.4);
}

// --- Das Tal des Mondes ------------------------------------------------------------

/// Hundert leere Dosen an einem Draht: Der Stoß läuft einmal um das Lager.
Bus _dosen(KlangZufall z) {
  final b = Bus(_n(3.4), ring: false);
  for (var feld = 0; feld < 7; feld++) {
    final p = Float64List(_n(2.6));
    for (var k = 0; k < 34; k++) {
      final x = z.naechste(), t = 0.02 + 0.11 * feld + 1.7 * math.pow(x, 1.7), a = (1 - 0.75 * x) * (0.4 + 0.6 * z.naechste()), g = 520 + 520 * z.naechste();
      _moden(p, z, t, 0.11 * a, [(g, 1, 0.09), (g * 2.32, 0.9, 0.07), (g * 3.9, 0.6, 0.05), (g * 6.1, 0.35, 0.03)]);
      _stoss(p, z, t, 0.3 * a, 0.0016, Filter.band(3300, q: 0.6));
    }
    b.mische(Probe.mono(p), 0, lage: -0.8 + 1.6 * feld / 6, g: 1 - 0.06 * feld);
  }
  b.addiere(Raum.neu(0.5, vor: 0.012, dumpf: 0.6, samen: 975).hall(b), 0.14);
  return b..blende(ein: 0.001, aus: 0.5);
}

const _mondSchlag = 0.46;

/// „Der Mond zieht seine Runde“: ein langsamer Walzer in Des, die Schallplatte
/// aus dem Zeichenzelt. Gesungen wird eine Zeile, die Geige antwortet mit dem
/// Motiv des Spiels.
Float64List _mondlied(KlangZufall z, {int strophen = 1}) {
  const s = _mondSchlag;
  final b = Bus(_n((24 * strophen + 5) * s), ring: false);
  double hz(int midi) => 440 * math.pow(2, (midi - 69) / 12).toDouble();
  // Takt für Takt: Bass auf eins, Akkord auf zwei und drei.
  const takte = [(42, [58, 61, 66]), (41, [56, 61, 65]), (44, [54, 60, 63]), (37, [56, 61, 65]), (46, [58, 61, 65]), (41, [57, 60, 63]), (46, [58, 61, 65]), (41, [57, 60, 63])];
  for (var strophe = 0; strophe < strophen; strophe++) {
    final ab = 24 * strophe * s;
    for (final (i, (bass, griff)) in takte.indexed) {
      final t = ab + (1 + 3 * i) * s;
      b.mische(kontrabass(hz(bass), s * 1.5, 0.8, z), _n(t), g: 0.9);
      for (final schlag in const [1, 2]) {
        for (final m in griff) {
          b.mische(barklavier(hz(m), s * 0.42, 0.45, z), _n(t + schlag * s + 0.008 * z.naechste()), g: 0.34);
          b.mische(akkordeon(hz(m), s * 0.5, 0.4, z), _n(t + schlag * s), g: 0.12);
        }
      }
    }
    // Die zweite Strophe spielt die Geige allein, eine Oktave höher.
    if (strophe.isEven) {
      const lied = [(65, 0.9, 'e'), (70, 0.2, 'm'), (70, 1.42, 'o'), (70, 0.38, 'm'), (68, 1.0, 'i'), (66, 2.0, 'a'), (65, 1.0, 'e'), (63, 2.75, 'u'), (63, 0.25, 'm'), (61, 2.4, 'e')];
      b.mische(Probe.mono(_stimme(z, lied, s, tuer: 5200)), _n(ab), g: 2.6);
    } else {
      b.mische(linie([for (final (t, dauer, midi) in const [(0.0, 1.0, 77), (1.0, 2.0, 82), (3.0, 1.0, 80), (4.0, 2.0, 78), (6.0, 1.0, 77), (7.0, 3.0, 75), (10.0, 2.6, 73)]) LinienTon(t * s, dauer * s * 0.98, hz(midi), 0.75)], LinienArt.geige, z), _n(ab), g: 0.7);
    }
    b.mische(linie([for (final (t, dauer, midi) in const [(13.0, 2.0, 70), (15.0, 1.0, 73), (16.0, 3.0, 69), (19.0, 1.0, 65), (20.0, 1.0, 70), (21.0, 1.0, 73), (22.0, 1.9, 72)]) LinienTon(t * s, dauer * s * 0.98, hz(midi), 0.8)], LinienArt.geige, z), _n(ab), g: 0.75);
  }
  if (strophen > 1) {
    // Schluss: noch einmal der Grundton, alle zusammen.
    final t = (1 + 24 * strophen) * s;
    for (final m in const [46, 53, 58, 61, 65]) {
      b.mische(barklavier(hz(m), s * 3, 0.55, z), _n(t), g: 0.5);
    }
    b.mische(linie([LinienTon(t, s * 2.6, hz(70), 0.8)], LinienArt.geige, z), 0, g: 0.75);
  }
  return Float64List.fromList([for (var i = 0; i < b.l.length; i++) 0.5 * (b.l[i] + b.r[i])]);
}

/// Eine ganze Seite der Platte und was danach kommt: Auslaufrille, Nadel hoch,
/// kurbeln, Nadel auf. Beginnt und endet in der Stille, für [quelleGrammophon].
Bus grammophonSeite(KlangZufall z, double dauer) {
  final lied = _mondlied(z, strophen: 3), spielt = (24 * 3 + 5) * _mondSchlag;
  final klang = _trichter(z, lied, spielt + 2.2, _eiert, aus: 0.05);
  final b = Bus(_n(dauer), ring: false)..mische(Probe(klang.l, klang.r), 0);
  final p = Float64List(_n(dauer) - _n(spielt) - 1);
  // Der Arm hebt ab, und nach dem Kurbeln setzt eine neue Nadel auf.
  _stoss(p, z, 2.2, 0.09, 0.003, Filter.band(1500, q: 0.9));
  _moden(p, z, 2.23, 0.03, const [(520, 1, 0.03), (1340, 0.6, 0.02)]);
  var t = 3.6;
  for (var k = 0; k < 44; k++) {
    _moden(p, z, t, 0.022 * (0.7 + 0.3 * math.sin(zweiPi * k / 11)), const [(1650, 1, 0.008), (2900, 0.6, 0.006), (430, 0.6, 0.014)]);
    t += 0.045;
  }
  final ende = p.length / musikRate;
  _stoss(p, z, ende - 0.7, 0.12, 0.004, Filter.band(1300, q: 0.8));
  final rausch = Filter.band(2900, q: 0.5);
  for (var i = _n(ende - 0.66); i < p.length; i++) {
    p[i] += 0.010 * rausch.schritt(z.rauschen()) * weich((ende - i / musikRate) / 0.03);
  }
  return b..mische(Probe.mono(p), _n(spielt));
}

/// Aus dem Trichter: schmal, blechern, mit Knistern. [stelle] sagt, wo in der
/// Rille die Nadel nach soundso viel Sekunden steht.
Bus _trichter(KlangZufall z, Float64List lied, double dauer, double Function(double s) stelle, {double aus = 1.2, double klack = 0}) {
  // Achtundsiebzig Umdrehungen in der Minute.
  const umlauf = 60 / 78;
  final p = Float64List(_n(dauer));
  final unten = Filter.hoch(330, q: 0.8), oben = Filter.tief(3300, q: 0.8), blech = Filter.glocke(880, 6, q: 1.6), nase = Filter.glocke(1750, 5, q: 1.8), zisch = Filter.band(2900, q: 0.5);
  final knister = Filter.band(2300, q: 0.7);
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate, kopf = stelle(s) * musikRate, k = kopf.floor(), r = kopf - k;
    var x = k >= 0 && k + 1 < lied.length ? lied[k] * (1 - r) + lied[k + 1] * r : 0.0;
    x = math.atan(2.2 * x) / 2.2;
    var staub = z.naechste() < 0.00055 ? 1.6 * z.rauschen() : 0.0;
    // Der Kratzer kommt bei jeder Umdrehung wieder.
    if ((s % umlauf) < 1 / musikRate) staub += 1.3;
    p[i] = (nase.schritt(blech.schritt(oben.schritt(unten.schritt(x)))) + 0.010 * zisch.schritt(z.rauschen()) + 0.16 * knister.schritt(staub)) * weich(s / 0.03) * weich((dauer - s) / aus);
  }
  if (klack > 0) {
    for (var t = klack; t < dauer - aus * 0.5; t += umlauf) {
      _stoss(p, z, t, 0.10, 0.002, Filter.band(1700, q: 0.8));
      _moden(p, z, t, 0.028, const [(410, 1, 0.02), (930, 0.6, 0.012)]);
    }
  }
  return _raum(p, raum: Raum.neu(0.35, vor: 0.004, dumpf: 0.75, samen: 976), hall: 0.16, nach: 0.35);
}

/// Die Platte eiert: Der Teller läuft an und schwankt bei jeder Umdrehung.
double _eiert(double s) => s - 0.10 * (1 - math.exp(-s / 0.12)) + 0.0011 * math.sin(zweiPi * 1.3 * s);

/// Eine Zeile vom Lieblingslied, dann antwortet die Geige und geht davon.
Bus _grammophon(KlangZufall z) => _trichter(z, _mondlied(z), 11.2, _eiert, aus: 3.2);

/// Dieselbe Platte bleibt an ihrem Kratzer hängen: „der Mond, der Mond“. Es
/// stößt sie niemand an.
Bus _haengt(KlangZufall z) {
  const umlauf = 60 / 78, ab = 0.62 * _mondSchlag, erst = ab + umlauf;
  return _trichter(z, _mondlied(z), 13.5, (s) => s < erst ? _eiert(s) : _eiert(ab + (s - erst) % umlauf), aus: 4.5, klack: erst);
}

/// Dem Grammophon läuft in der Nacht die Feder ab: „Mond“, jedes Mal tiefer.
Bus _abgelaufen(KlangZufall z) {
  const umlauf = 60 / 78, ab = 0.62 * _mondSchlag;
  // Weg unter der Nadel: erst volle Fahrt, dann wird der Teller müde.
  double weg(double s) => s < 1.6 ? s : 1.6 + 1.9 * (1 - math.exp(-(s - 1.6) / 1.9));
  return _trichter(z, _mondlied(z), 7.6, (s) => _eiert(ab + weg(s) % umlauf), aus: 2.4);
}

/// Jemand tippt an den Arm: Nach zwei Tagen findet das Lied aus seiner Rille
/// und geht bis zum Ende.
Bus _ausgang(KlangZufall z) {
  const umlauf = 60 / 78, ab = 0.62 * _mondSchlag, frei = 3 * umlauf;
  final lied = _mondlied(z), dauer = frei + lied.length / musikRate - ab + 0.4;
  final b = _trichter(z, lied, dauer, (s) => _eiert(ab + (s < frei ? s % umlauf : s - frei)), aus: 1.0);
  final p = Float64List(_n(0.3));
  _stoss(p, z, 0, 0.10, 0.006, Filter.band(700, q: 0.8));
  return b..mische(Probe.mono(p), _n(frei - 0.02));
}

/// Tausend Knöpfe rieseln aus einem kaputten Koffer, die letzten rollen noch.
Bus _knoepfe(KlangZufall z) {
  final b = Bus(_n(3.9), ring: false);
  for (var feld = 0; feld < 5; feld++) {
    final p = Float64List(_n(3.8));
    for (var k = 0; k < 190; k++) {
      final x = z.naechste(), t = 0.02 + 2.3 * math.pow(x, 1.5), f = 1300 + 3900 * math.pow(z.naechste(), 1.3).toDouble();
      final a = (0.3 + 0.7 * z.naechste()) * (1 - 0.6 * x);
      _moden(p, z, t.toDouble(), 0.10 * a, [(f, 1, 0.012), (f * 1.62, 0.6, 0.008), (f * 0.37, 0.4, 0.014)]);
    }
    // Einer rollt auf dem Rand davon und legt sich hin.
    if (feld == 3) {
      var t = 2.3;
      for (var pause = 0.13; pause > 0.016 && t < 3.6; pause *= 0.88) {
        _moden(p, z, t, 0.05 + 0.02 * z.naechste(), const [(2650, 1, 0.014), (4300, 0.6, 0.009), (980, 0.4, 0.016)]);
        t += pause;
      }
    }
    b.mische(Probe.mono(p), 0, lage: -0.7 + 1.4 * feld / 4);
  }
  b.addiere(Raum.neu(0.4, vor: 0.005, dumpf: 0.7, samen: 977).hall(b), 0.14);
  return b..blende(ein: 0.001, aus: 0.3);
}

/// Zwei kleine Schalen und ein Klöppel, fünfundzwanzig Schläge in der Sekunde.
void _weckerglocke(Float64List p, KlangZufall z, double ab, double dauer, double a) {
  for (var k = 0; k < dauer * 25; k++) {
    final t = ab + k / 25 + 0.002 * z.naechste(), f = k.isEven ? 1980.0 : 2230.0;
    _moden(p, z, t, a * (0.8 + 0.2 * z.naechste()), [(f, 1, 0.42), (f * 2.41, 0.5, 0.2), (f * 3.86, 0.22, 0.1)]);
    _stoss(p, z, t, 0.3 * a, 0.001, Filter.hoch(3800));
  }
}

/// Das Feldtelefon: Man dreht die Kurbel, und in einem anderen Zelt klingelt es.
Bus _feldtelefon(KlangZufall z) {
  final p = Float64List(_n(3.4)), fern = Float64List(_n(3.4));
  var t = 0.03;
  for (var k = 0; k < 62; k++) {
    final x = k / 62, a = 0.7 + 0.3 * math.sin(zweiPi * 3.5 * x);
    _moden(p, z, t, 0.08 * a, const [(1460, 1, 0.012), (2720, 0.7, 0.008), (430, 0.6, 0.02)]);
    _stoss(p, z, t, 0.10 * a, 0.0012, Filter.band(2600, q: 0.8));
    t += 0.018 + 0.008 * math.pow(2 * x - 1, 2);
  }
  _weckerglocke(fern, z, 1.45, 0.9, 0.06);
  final wand = Filter.tief(2600, q: 0.6);
  for (var i = 0; i < p.length; i++) {
    p[i] += 0.8 * wand.schritt(fern[i]);
  }
  return _raum(p, raum: Raum.neu(0.6, vor: 0.01, dumpf: 0.6, samen: 978), hall: 0.22, nach: 0.5);
}

/// Mitten im Sandsturm klingelt es, ein einziges Mal. Oder es war dein Ohr.
Bus _sturmklingel(KlangZufall z) {
  final b = _sandsturm(z), p = Float64List(_n(3.2));
  _weckerglocke(p, z, 0.02, 0.62, 0.05);
  final fern = Filter.tief(2400, q: 0.6), unten = Filter.hoch(900);
  final still = b.l.fold(0.0, (m, x) => math.max(m, x.abs()));
  for (var i = 0; i < p.length; i++) {
    p[i] = unten.schritt(fern.schritt(p[i]));
  }
  final laut = p.fold(0.0, (m, x) => math.max(m, x.abs()));
  final q = Probe.mono(p);
  kanten(q, ein: 0.02, aus: 0.2);
  return b..mische(q, _n(2.15), g: 0.5 * still / laut, lage: 0.35);
}

/// Der Benzinmotor hustet zweimal und geht aus.
Bus _motorstirbt(KlangZufall z) {
  final p = Float64List(_n(3.7));
  final bauch = Filter.band(82, q: 1.5), kasten = Filter.band(230, q: 1.2), blech = Filter.band(610, q: 1.4), wand = Wanderer(z, 3);
  // Er läuft, würgt, fängt sich, würgt noch einmal und dreht aus.
  double gas(double s) => s < 0.9 ? 1 : s < 1.12 ? 0.12 : s < 1.5 ? 0.9 : s < 1.86 ? 0.08 : s < 2.1 ? 0.8 : 0;
  var ph = 0.0, dreht = 17.0, druck = 0.0;
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate, g = gas(s);
    dreht += ((g > 0.5 ? 17 + 1.2 * wand.schritt() : g > 0 ? 7 : 0) - dreht) * (1 - math.exp(-1 / ((g > 0 ? 0.12 : 0.38) * musikRate)));
    if ((ph += dreht / musikRate) >= 1 && dreht > 2.2) {
      ph -= 1;
      druck = (0.25 + 0.75 * g) * (0.8 + 0.4 * z.naechste());
    }
    druck *= math.exp(-1 / (musikRate * 0.008));
    final n = druck * (0.7 + 0.6 * z.rauschen());
    p[i] = weich(s / 0.08) * (bauch.schritt(n) * 1.5 + kasten.schritt(n) + blech.schritt(n) * 0.35);
  }
  // Der Husten: Es knallt im Auspuff.
  for (final (t, a) in const [(0.98, 0.7), (1.70, 1.0)]) {
    _stoss(p, z, t, 0.8 * a, 0.022, Filter.band(180, q: 0.7));
    _stoss(p, z, t, 0.35 * a, 0.012, Filter.band(900, q: 0.6));
  }
  // Ein letztes Seufzen aus dem Tank.
  final seufz = Filter.band(1400, q: 0.8);
  for (var i = 0; i < _n(0.7); i++) {
    final s = i / musikRate;
    p[_n(2.75) + i] += 0.05 * seufz.schritt(z.rauschen()) * weich(s / 0.05) * math.exp(-s / 0.22);
  }
  return _raum(p, raum: Raum.neu(0.5, vor: 0.01, dumpf: 0.65, samen: 979), hall: 0.16, nach: 0.4);
}

/// Ein kleines Kamel holt tief Luft und niest den halben Sturm aus.
Bus _niesen(KlangZufall z) {
  final p = Float64List(_n(2.4));
  final luft = Filter.band(900, q: 1.4), zisch = Filter.band(2700, q: 0.6), nuester = Filter.band(1150, q: 0.9);
  final mund = Filter.band(640, q: 4), gaumen = Filter.band(1500, q: 5);
  final o = Schwinger(z.naechste());
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate;
    // Zweimal zieht es Luft, beim zweiten Mal höher.
    for (final (ab, dauer, f, a) in const [(0.02, 0.32, 750.0, 0.6), (0.42, 0.46, 1050.0, 1.0)]) {
      final x = (s - ab) / dauer;
      if (x < 0 || x > 1) continue;
      if (i & 63 == 0) luft.stimme(Filter.band(f * (1 + 0.7 * x), q: 1.4));
      p[i] += 0.4 * a * luft.schritt(z.rauschen()) * math.sin(math.pi * math.pow(x, 1.4));
      p[i] += 0.10 * a * mund.schritt(o.saege(210 + 160 * x)) * math.sin(math.pi * x);
    }
    final n = s - 1.02;
    if (n < 0) continue;
    // Hatschi: erst die Stimme, dann alles, was in der Nase war.
    final stoss = weich(n / 0.012) * math.exp(-n / 0.13), flattern = 0.65 + 0.35 * math.sin(zweiPi * 27 * n), w = z.rauschen();
    p[i] += stoss * (0.9 * nuester.schritt(w) + 1.1 * zisch.schritt(w)) * (n > 0.14 ? flattern : 1);
    final ruf = o.saege(math.max(160, 330 - 420 * n));
    p[i] += 0.8 * weich(n / 0.01) * math.exp(-n / 0.09) * (mund.schritt(ruf) + 0.7 * gaumen.schritt(ruf));
  }
  // Sand rieselt hinterher.
  for (var k = 0; k < 90; k++) {
    _moden(p, z, 1.1 + 1.1 * math.pow(z.naechste(), 1.6).toDouble(), 0.03 * z.naechste(), [(3800 + 3000 * z.naechste(), 1, 0.005)]);
  }
  return _raum(p, raum: Raum.neu(0.4, vor: 0.008, dumpf: 0.7, samen: 980), hall: 0.12, nach: 0.35);
}

/// Ein Eimer an der Winde, tief hinunter, und unten platscht es.
Bus _brunnen(KlangZufall z) {
  final nah = Float64List(_n(3.8)), tief = Float64List(_n(3.8));
  var t = 0.05;
  for (var k = 0; t < 1.95; k++) {
    _moden(nah, z, t, 0.10 * (0.7 + 0.3 * z.naechste()), const [(360, 1, 0.03), (780, 0.7, 0.02), (1650, 0.3, 0.012)]);
    if (k % 5 == 2) _moden(nah, z, t + 0.02, 0.035, const [(1180, 1, 0.09), (1610, 0.6, 0.07)]);
    t += 0.12 - 0.045 * math.min(1, k / 9);
  }
  _stoss(tief, z, 2.12, 0.9, 0.06, Filter.band(420, q: 0.6));
  _stoss(tief, z, 2.14, 0.5, 0.11, Filter.band(1500, q: 0.5));
  for (var k = 0; k < 22; k++) {
    final ab = 2.2 + 0.7 * math.pow(z.naechste(), 1.5), f = 380 + 700 * z.naechste();
    var ph = 0.0;
    for (var i = 0; i < _n(0.07); i++) {
      final s = i / musikRate;
      ph += f * (1 + 3 * s) / musikRate;
      tief[_n(ab.toDouble()) + i] += 0.14 * (0.3 + 0.7 * z.naechste()) * math.sin(zweiPi * ph) * weich(s / 0.003) * math.exp(-s / 0.018);
    }
  }
  final b = _raum(nah, raum: Raum.neu(0.5, vor: 0.008, dumpf: 0.6, samen: 981), hall: 0.15, nach: 1.4);
  return b..addiere(_raum(tief, raum: Raum.neu(1.9, vor: 0.02, dumpf: 0.5, samen: 982), hall: 0.9, nach: 1.4), 0.8);
}

/// Tee aus großer Höhe: Der Strahl trifft das Glas, und mit jedem Fingerbreit
/// steigt der Ton. Kein Tropfen geht daneben.
Bus _einschenken(KlangZufall z) {
  const ende = 2.7;
  final p = Float64List(_n(ende + 0.3));
  final strahl = Filter.band(2300, q: 0.7), glas = Filter.band(700, q: 5);
  for (var i = 0; i < _n(ende); i++) {
    final s = i / musikRate, x = s / ende, h = weich(s / 0.06) * weich((ende - s) / 0.16), w = z.rauschen();
    if (i & 127 == 0) glas.stimme(Filter.band(620 + 1050 * x * x, q: 5));
    p[i] += h * (0.10 * strahl.schritt(w) + 0.55 * glas.schritt(w));
  }
  for (var k = 0; k < 230; k++) {
    final x = z.naechste(), ab = 0.05 + (ende - 0.15) * x, f = (700 + 900 * x) * (0.75 + 0.8 * z.naechste());
    var ph = 0.0;
    final a = 0.07 * math.pow(z.naechste(), 1.6);
    for (var i = 0; i < _n(0.035); i++) {
      final s = i / musikRate;
      ph += f * (1 + 5 * s) / musikRate;
      p[_n(ab) + i] += a * math.sin(zweiPi * ph) * weich(s / 0.002) * math.exp(-s / 0.008);
    }
  }
  // Zwei Tropfen zum Schluss.
  _moden(p, z, ende + 0.02, 0.05, const [(1900, 1, 0.03)]);
  _moden(p, z, ende + 0.16, 0.03, const [(2140, 1, 0.03)]);
  return _raum(p, raum: Raum.neu(0.3, vor: 0.004, dumpf: 0.7, samen: 983), hall: 0.12, nach: 0.3);
}

/// Zwei Finger, eine Reiseschreibmaschine: Tasten, Glocke, Wagen zurück.
Bus _schreibmaschine(KlangZufall z) {
  final p = Float64List(_n(4.1));
  void taste(double t, double a) {
    _stoss(p, z, t, 0.10 * a, 0.004, Filter.band(700, q: 0.8));
    // Der Hebel schlägt auf die Walze.
    final auf = t + 0.022;
    _stoss(p, z, auf, 0.75 * a, 0.0022, Filter.band(2500, q: 0.6));
    _moden(p, z, auf, 0.22 * a, const [(310, 1, 0.03), (870, 0.8, 0.022), (2140, 0.6, 0.016), (4100, 0.35, 0.01)]);
    _moden(p, z, auf + 0.045, 0.05 * a, const [(1250, 1, 0.012), (3000, 0.5, 0.008)]);
  }

  var t = 0.02;
  for (final pause in const [0.17, 0.14, 0.21, 0.15, 0.13, 0.30, 0.16, 0.14, 0.19, 0.15, 0.24]) {
    taste(t, 0.75 + 0.25 * z.naechste());
    t += pause * (0.93 + 0.14 * z.naechste());
  }
  _moden(p, z, t - 0.05, 0.13, const [(2790, 1, 1.1), (5640, 0.4, 0.6), (7900, 0.2, 0.3)]);
  t += 0.36;
  for (var k = 0; k < 34; k++) {
    final x = k / 34;
    _moden(p, z, t, 0.05 + 0.05 * x, const [(1760, 1, 0.008), (3350, 0.7, 0.006)]);
    t += 0.0115 - 0.003 * x;
  }
  _stoss(p, z, t, 0.6, 0.012, Filter.band(330, q: 0.7));
  _moden(p, z, t, 0.22, const [(180, 1, 0.05), (640, 0.7, 0.03), (1900, 0.3, 0.02)]);
  taste(t + 0.42, 0.9);
  return _raum(p, raum: Raum.neu(0.3, vor: 0.004, dumpf: 0.7, samen: 984), hall: 0.12, nach: 0.4);
}

/// Aus dem Lautsprecher kommt ein Orchester, tausend Kilometer weit weg: ein
/// Walzer auf Kurzwelle, mit Schwund und Rauschen.
Bus _tanzfunk(KlangZufall z) {
  const s = 0.36, takte = 8;
  final b = Bus(_n((3 * takte + 4) * s), ring: false);
  double hz(int midi) => 440 * math.pow(2, (midi - 69) / 12).toDouble();
  const griffe = [(43, [59, 62, 67]), (43, [59, 62, 67]), (40, [59, 64, 67]), (38, [60, 62, 66]), (45, [60, 64, 67]), (38, [60, 62, 66]), (43, [59, 62, 67]), (43, [59, 62, 67])];
  for (final (i, (bass, griff)) in griffe.indexed) {
    final t = 3 * i * s;
    b.mische(kontrabass(hz(bass), s * 1.2, 0.8, z), _n(t), g: 0.9);
    for (final schlag in const [1, 2]) {
      // Der Wiener Walzer kommt auf der Zwei ein wenig zu früh.
      final ab = t + schlag * s - (schlag == 1 ? 0.03 : 0);
      for (final m in griff) {
        b.mische(streicher(hz(m), s * 0.4, 0.5, z), _n(math.max(0, ab)), g: 0.4);
      }
    }
  }
  const melodie = [(0.0, 1.0, 71), (1.0, 1.0, 74), (2.0, 1.0, 79), (3.0, 3.0, 78), (6.0, 1.0, 76), (7.0, 1.0, 79), (8.0, 1.0, 83), (9.0, 3.0, 81), (12.0, 1.0, 72), (13.0, 1.0, 76), (14.0, 1.0, 81), (15.0, 2.0, 78), (17.0, 1.0, 74), (18.0, 5.0, 79)];
  for (final (um, g) in const [(0, 0.9), (-12, 0.6)]) {
    b.mische(linie([for (final (ab, dauer, m) in melodie) LinienTon(ab * s + 0.01, dauer * s * 0.97, hz(m + um), 0.8)], LinienArt.geige, z), 0, g: g);
  }
  return _rundfunk(z, b, samen: 985);
}

/// Eine Kapelle aus sehr weiter Ferne: Beim Einstellen pfeift es, dann sitzt
/// der Sender, schwindet und kommt wieder.
Bus _rundfunk(KlangZufall z, Bus b, {required int samen}) {
  final p = Float64List(b.l.length);
  final unten = Filter.hoch(300), oben = Filter.tief(2500, q: 0.8), rausch = Filter.band(1900, q: 0.5), schwund = Wanderer(z, 0.7), feld = Wanderer(z, 3);
  final dauer = p.length / musikRate;
  var ph = 0.0;
  for (var i = 0; i < p.length; i++) {
    final t = i / musikRate, da = 0.72 + 0.34 * schwund.schritt() + 0.06 * feld.schritt(), rein = weich((t - 0.15) / 0.5);
    // Beim Einstellen pfeift es, dann sitzt der Sender.
    ph += (2300 * math.exp(-t / 0.16) + 60) / musikRate;
    p[i] = (oben.schritt(unten.schritt(math.atan(1.6 * 0.5 * (b.l[i] + b.r[i])))) * da * rein + rausch.schritt(z.rauschen()) * (0.05 + 0.10 * (1 - da).abs() + 0.16 * (1 - rein)) + 0.05 * math.sin(zweiPi * ph) * math.exp(-t / 0.22)) * weich(t / 0.01) * weich((dauer - t) / 2.6);
  }
  return _raum(p, raum: Raum.neu(0.3, vor: 0.004, dumpf: 0.7, samen: samen), hall: 0.12, nach: 0.3);
}

/// Mailand: ein Sopran, der sich von nichts aufhalten lässt.
Bus _oper(KlangZufall z) {
  const s = 0.44;
  final b = Bus(_n(22 * s), ring: false);
  for (final (i, (bass, griff)) in const [(41, [60, 65, 69]), (45, [60, 64, 69]), (46, [58, 62, 65]), (48, [58, 64, 67]), (41, [57, 60, 65])].indexed) {
    final t = 4 * i * s;
    b.mische(kontrabass(frequenz(bass), s * 3, 0.8, z), _n(t), g: 0.8);
    for (var k = 0; k < 8; k++) {
      final m = griff[const [0, 1, 2, 1][k % 4]];
      b.mische(streicher(frequenz(m), s * 0.5, 0.5, z), _n(t + k * s / 2), g: 0.4);
    }
  }
  b.mische(Probe.mono(_stimme(z, const [(77, 3, 'a'), (76, 0.5, 'e'), (74, 0.5, 'a'), (72, 2, 'o'), (69, 1, 'i'), (72, 1, 'a'), (74, 1.5, 'e'), (79, 2.5, 'a'), (77, 0.5, 'o'), (76, 0.5, 'a'), (74, 0.5, 'e'), (76, 0.5, 'i'), (77, 5.5, 'a')], s, tuer: 6000)), 0, g: 3.4);
  return _rundfunk(z, b, samen: 991);
}

/// Die Spieluhr vom Ladentisch: „Alle Vögel sind schon da“, die erste Zeile.
Bus _spieluhrlied(KlangZufall z) {
  final b = Bus(_n(9.2), ring: false);
  var t = 0.05;
  for (final (i, (midi, schlaege)) in const [(72, 1), (76, 1), (79, 1), (84, 1), (81, 1), (84, 1), (81, 1), (79, 2)].indexed) {
    b.mische(spieluhr(440 * math.pow(2, (midi - 69) / 12).toDouble(), 2.2, 0.6 + 0.1 * z.naechste(), z), _n(t), lage: 0.1);
    // Die Feder wird müde: Jeder Ton kommt ein wenig später.
    t += schlaege * (0.62 + 0.018 * i) + 0.012 * z.naechste();
  }
  b.addiere(Raum.neu(0.7, vor: 0.006, dumpf: 0.6, samen: 986).hall(b), 0.25);
  return b..blende(ein: 0.001, aus: 1.4);
}

/// Ein Bleistift rollt über den Tisch, fällt und bleibt liegen.
Bus _bleistift(KlangZufall z) {
  final p = Float64List(_n(2.1));
  var t = 0.02;
  for (var k = 0; k < 17; k++) {
    _moden(p, z, t, 0.07 + 0.02 * z.naechste(), const [(1240, 1, 0.012), (2580, 0.7, 0.009), (420, 0.6, 0.02)]);
    t += 0.085 - 0.0032 * k;
  }
  for (final (ab, a) in const [(0.30, 1.0), (0.43, 0.5), (0.50, 0.3), (0.545, 0.18)]) {
    _moden(p, z, t + ab, 0.22 * a, const [(1680, 1, 0.022), (3420, 0.8, 0.015), (720, 0.5, 0.02)]);
    _stoss(p, z, t + ab, 0.3 * a, 0.0012, Filter.band(3000, q: 0.7));
  }
  return _raum(p, raum: Raum.neu(0.35, vor: 0.004, dumpf: 0.65, samen: 987), hall: 0.14, nach: 0.3);
}

/// Ein Kasten, der brummt, obwohl der Motor steht. Innen dreht sich etwas
/// Kaltes, und gegen das Blech klopft ein Eisstück.
Bus _eiskasten(KlangZufall z) {
  const dauer = 5.2;
  final p = Float64List(_n(dauer));
  final blech = Filter.band(420, q: 1.2), rausch = Filter.band(700, q: 0.8), wand = Wanderer(z, 1.5);
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate, h = weich(s / 0.9) * weich((dauer - s) / 1.6), w = zweiPi * 50 * s;
    final um = 0.75 + 0.25 * math.sin(zweiPi * 1.15 * s);
    final brumm = math.sin(2 * w) + 0.55 * math.sin(3 * w + 0.4) + 0.4 * math.sin(4 * w) + 0.25 * math.sin(6 * w + 1) + 0.12 * math.sin(9 * w);
    p[i] = h * (0.22 * um * brumm + 0.5 * blech.schritt(0.12 * brumm * brumm * um) + 0.05 * (1 + 0.4 * wand.schritt()) * rausch.schritt(z.rauschen()));
  }
  for (var t = 0.9; t < dauer - 1.3; t += 0.87) {
    _moden(p, z, t, 0.05, const [(690, 1, 0.05), (1540, 0.7, 0.035), (2980, 0.3, 0.02)]);
  }
  return _raum(p, raum: Raum.neu(0.4, vor: 0.006, dumpf: 0.7, samen: 988), hall: 0.14, nach: 0.4);
}

/// Eine Handkurbel mit Getriebe: Bei jeder Umdrehung geht es einmal schwer und
/// einmal leicht.
Bus _kurbel(KlangZufall z) {
  const dauer = 4.4;
  final p = Float64List(_n(dauer));
  final surr = Filter.band(760, q: 2.2), kasten = Filter.band(240, q: 1.3), luft = Filter.band(1500, q: 0.7);
  final zahn = Schwinger(0), anker = Schwinger(0.3);
  var arm = 0.0, voll = 0;
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate, h = weich(s / 0.5) * weich((dauer - s) / 0.7);
    // Der Arm drückt hinunter und zieht hinauf.
    final tempo = 1.75 * (0.3 + 0.7 * h) * (1 + 0.22 * math.sin(zweiPi * arm));
    arm += tempo / musikRate;
    final x = zahn.saege(tempo * 38), y = anker.saege(tempo * 152);
    p[i] = h * (0.55 * kasten.schritt(x) + 0.30 * surr.schritt(x + 0.5 * y) + 0.12 * luft.schritt(z.rauschen()) * (0.6 + 0.4 * math.sin(zweiPi * arm)));
    if (arm.floor() > voll) {
      voll = arm.floor();
      _moden(p, z, s, 0.10 * h, const [(330, 1, 0.03), (940, 0.7, 0.02), (2300, 0.3, 0.012)]);
    }
  }
  return _raum(p, raum: Raum.neu(0.45, vor: 0.006, dumpf: 0.65, samen: 989), hall: 0.16, nach: 0.4);
}

/// Ein langes Seil im Sturm, straff wie eine Saite. Der Wind streicht es an,
/// und irgendwo daran schaukelt eine Laterne.
Bus _seil(KlangZufall z) {
  const dauer = 4.6;
  final p = Float64List(_n(dauer));
  final wind = Filter.band(480, q: 0.8), wand = Wanderer(z, 0.9), boe = Wanderer(z, 2.4), saite = Schwinger(0), koerper = Filter.tief(620, q: 0.8), hohl = Filter.band(174, q: 4);
  final r = RosaRauschen(z);
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate, h = weich(s / 0.8) * weich((dauer - s) / 1.5), g = 0.6 + 0.4 * boe.schritt();
    final x = koerper.schritt(saite.saege(58 * (1 + 0.012 * wand.schritt() + 0.01 * g)));
    p[i] = h * (0.32 * g * x + 0.5 * g * hohl.schritt(x) + 0.5 * wind.schritt(r.schritt()) * (0.5 + 0.7 * g));
  }
  for (final (t, a) in const [(0.9, 0.6), (1.75, 0.9), (2.6, 0.7), (3.4, 0.4)]) {
    _moden(p, z, t, 0.05 * a, const [(2100, 1, 0.12), (3370, 0.7, 0.09), (860, 0.5, 0.06)]);
    _moden(p, z, t + 0.07, 0.025 * a, const [(2100, 1, 0.1), (3370, 0.7, 0.08)]);
  }
  return _raum(p, raum: Raum.neu(0.4, vor: 0.006, dumpf: 0.7, samen: 990), hall: 0.12, nach: 0.4);
}

/// Sieben an einem Seil: Es knirscht, es ächzt, dann steht der Mast.
Bus _mast(KlangZufall z) {
  const dauer = 5.6;
  final p = Float64List(_n(dauer));
  final holz = [Filter.band(190, q: 5), Filter.band(415, q: 6), Filter.band(880, q: 6)], faser = Filter.band(2300, q: 0.8);
  var ph = 0.0;
  // Drei Züge, jeder länger; das Holz ruckt über seine eigene Reibung.
  for (final (ab, lang, von, bis, a) in const [(0.1, 0.9, 34.0, 52.0, 0.6), (1.3, 1.0, 30.0, 58.0, 0.8), (2.6, 1.7, 24.0, 76.0, 1.0)]) {
    final wand = Wanderer(z, 9);
    for (var i = 0; i < _n(lang); i++) {
      final u = i / _n(lang), f = von + (bis - von) * u * u + 9 * wand.schritt();
      ph += f / musikRate;
      final ruck = ph >= 1 ? 1.0 : 0.0;
      if (ph >= 1) ph -= 1;
      var x = 0.0;
      for (final h in holz) {
        x += h.schritt(ruck * (6 + 3 * z.rauschen()));
      }
      p[_n(ab) + i] += a * math.sin(math.pi * math.pow(u, 0.7)) * (x + 0.012 * faser.schritt(z.rauschen()));
    }
  }
  // Er steht: ein Stoß im Boden, und die Drähte spannen sich.
  _stoss(p, z, 4.35, 0.9, 0.05, Filter.tief(140));
  _stoss(p, z, 4.35, 0.25, 0.02, Filter.band(620, q: 0.7));
  _moden(p, z, 4.38, 0.10, const [(172, 1, 0.9), (344, 0.6, 0.7), (518, 0.4, 0.5), (1290, 0.12, 0.3)]);
  return _raum(p, raum: Raum.neu(0.6, vor: 0.012, dumpf: 0.7, samen: 992), hall: 0.12, nach: 0.5);
}

/// Zwei Lichter in der Wüste, und dann hupen sie.
Bus _hupe(KlangZufall z) {
  final p = Float64List(_n(2.6)), s1 = Schwinger(0), s2 = Schwinger(0.3), hals = Filter.band(720, q: 1.6), weit = Filter.tief(1900, q: 0.6);
  for (final (ab, lang) in const [(0.05, 0.42), (0.72, 1.05)]) {
    for (var i = 0; i < _n(lang); i++) {
      final s = i / musikRate, h = weich(s / 0.02) * weich((lang - s) / 0.05), f = 1 - 0.05 * math.exp(-s / 0.03);
      final x = math.atan(2.4 * (s1.saege(311 * f) + 0.8 * s2.saege(392 * f)));
      p[_n(ab) + i] += h * weit.schritt(hals.schritt(x) + 0.25 * x);
    }
  }
  return _raum(p, raum: Raum.neu(1.1, vor: 0.05, dumpf: 0.6, samen: 993), hall: 0.30, nach: 1.1);
}

/// Die Dose gibt nach: „plopp“, und der Deckel klappert auf den Tisch.
Bus _plopp(KlangZufall z) {
  final p = Float64List(_n(1.1));
  var ph = 0.0;
  for (var i = 0; i < _n(0.09); i++) {
    final s = i / musikRate;
    ph += (310 + 900 * s / 0.09) / musikRate;
    p[i] += 0.9 * math.sin(zweiPi * ph) * weich(s / 0.002) * math.exp(-s / 0.022);
  }
  _stoss(p, z, 0, 0.35, 0.004, Filter.band(1500, q: 0.7));
  for (final (t, a) in const [(0.30, 1.0), (0.41, 0.6), (0.49, 0.42), (0.55, 0.3), (0.60, 0.22), (0.64, 0.15)]) {
    _moden(p, z, t, 0.14 * a, const [(1180, 1, 0.09), (2270, 0.8, 0.07), (3610, 0.5, 0.05), (640, 0.4, 0.05)]);
  }
  return _raum(p, raum: Raum.neu(0.3, vor: 0.004, dumpf: 0.7, samen: 994), hall: 0.12, nach: 0.3);
}

/// Clara siebt: Sand rieselt, Steinchen hüpfen im Draht, dann hält sie an.
Bus _sieb(KlangZufall z) {
  const takt = 0.29, zahl = 11;
  final p = Float64List(_n(zahl * takt + 0.9)), fein = Filter.band(4300, q: 0.6), grob = Filter.band(1700, q: 0.8);
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate, k = s / takt, h = k < zahl ? math.pow(math.sin(math.pi * (k % 1)), 1.6) * (k.floor().isEven ? 1.0 : 0.75) : 0.0;
    final rest = k < zahl ? 1.0 : math.exp(-(s - zahl * takt) / 0.16);
    p[i] = 0.42 * fein.schritt(z.rauschen()) * (h + 0.12 * rest) + 0.24 * grob.schritt(z.rauschen()) * h;
  }
  for (var k = 0; k < zahl; k++) {
    _moden(p, z, k * takt + 0.10, 0.05, const [(410, 1, 0.04), (890, 0.5, 0.03)]);
    for (var j = 0; j < 7; j++) {
      _moden(p, z, k * takt + takt * z.naechste(), 0.05 * z.naechste(), [(2600 + 2600 * z.naechste(), 1, 0.012), (1400 + 700 * z.naechste(), 0.5, 0.014)]);
    }
  }
  // Eins springt noch.
  for (final t in const [0.12, 0.27, 0.37, 0.44]) {
    _moden(p, z, zahl * takt + t, 0.045, const [(3300, 1, 0.014), (1700, 0.6, 0.016)]);
  }
  return _raum(p, raum: Raum.neu(0.4, vor: 0.006, dumpf: 0.7, samen: 995), hall: 0.08, nach: 0.3);
}

/// Adelheid klopft einen Teppich, der schon lange sauber ist.
Bus _teppich(KlangZufall z) {
  final p = Float64List(_n(3.5));
  for (final (t, a) in const [(0.25, 0.8), (0.95, 1.0), (1.62, 0.9), (2.42, 1.0)]) {
    // Der Klopfer pfeift, dann der dumpfe Schlag, dann der Staub.
    final f = Filter.band(1200, q: 1.1);
    for (var i = 0; i < _n(0.16); i++) {
      final u = i / _n(0.16);
      p[_n(t - 0.16) + i] += 0.10 * a * f.schritt(z.rauschen()) * u * u;
    }
    _stoss(p, z, t, 1.0 * a, 0.035, Filter.band(125, q: 0.8));
    _stoss(p, z, t, 0.55 * a, 0.014, Filter.band(520, q: 0.7));
    _stoss(p, z, t + 0.02, 0.05 * a, 0.09, Filter.band(3600, q: 0.5));
  }
  return _raum(p, raum: Raum.neu(0.5, vor: 0.03, dumpf: 0.6, samen: 996), hall: 0.14, nach: 0.4);
}

/// Ein Schlüssel, so lang wie ein Suppenlöffel: vom Brett, ins Schloss, zwei
/// Umdrehungen, und das Gitter geht auf.
Bus _schluessel(KlangZufall z) {
  final p = Float64List(_n(3.9));
  for (final (t, a) in const [(0.05, 1.0), (0.17, 0.6), (0.25, 0.7), (0.43, 0.4), (0.60, 0.5), (0.68, 0.3)]) {
    _moden(p, z, t, 0.09 * a, const [(2140, 1, 0.22), (3480, 0.8, 0.16), (5230, 0.5, 0.1)]);
  }
  _stoss(p, z, 1.05, 0.25, 0.012, Filter.band(1500, q: 0.8));
  _moden(p, z, 1.08, 0.12, const [(730, 1, 0.05), (1620, 0.6, 0.04)]);
  for (final t in const [1.45, 1.92]) {
    _stoss(p, z, t, 0.7, 0.012, Filter.band(420, q: 0.8));
    _moden(p, z, t, 0.35, const [(196, 1, 0.12), (438, 0.8, 0.10), (1130, 0.4, 0.06)]);
    _moden(p, z, t + 0.09, 0.14, const [(860, 1, 0.05), (1940, 0.5, 0.04)]);
  }
  // Die Angel klagt.
  final angel = [Filter.band(540, q: 9), Filter.band(1090, q: 9), Filter.band(1730, q: 8)], wand = Wanderer(z, 5);
  var ph = 0.0;
  for (var i = 0; i < _n(1.35); i++) {
    final u = i / _n(1.35);
    ph += (150 + 90 * math.sin(math.pi * u) + 22 * wand.schritt()) / musikRate;
    final ruck = ph >= 1 ? 4.0 : 0.0;
    if (ph >= 1) ph -= 1;
    var x = 0.0;
    for (final a in angel) {
      x += a.schritt(ruck);
    }
    p[_n(2.35) + i] += 0.5 * x * math.pow(math.sin(math.pi * u), 1.4);
  }
  return _raum(p, raum: Raum.neu(1.5, vor: 0.014, dumpf: 0.45, samen: 997), hall: 0.34, nach: 1.3);
}

/// Ein Stück Kreide fällt, und die Taube auf der Fensterbank fliegt auf.
Bus _taube(KlangZufall z) {
  final p = Float64List(_n(2.6));
  for (final (t, a) in const [(0.02, 1.0), (0.13, 0.5), (0.20, 0.35), (0.25, 0.2)]) {
    _moden(p, z, t, 0.16 * a, const [(2450, 1, 0.02), (4100, 0.6, 0.014), (1250, 0.4, 0.02)]);
  }
  final luft = Filter.band(900, q: 0.6), feder = Filter.band(2700, q: 0.7);
  var t = 0.55, pause = 0.085;
  for (var k = 0; t < 2.2; k++) {
    final a = math.min(1, 0.5 + 0.2 * k) * weich((2.35 - t) / 1.2), n = _n(pause * 0.9);
    for (var i = 0; i < n; i++) {
      final u = i / n;
      p[_n(t) + i] += a * (0.55 * luft.schritt(z.rauschen()) + 0.28 * feder.schritt(z.rauschen())) * math.pow(math.sin(math.pi * u), 2);
    }
    // Beim Aufschlagen klatschen die Flügel aneinander.
    if (k < 6) _stoss(p, z, t + pause * 0.4, 0.22 * a, 0.006, Filter.band(1500, q: 0.7));
    t += pause;
    pause *= 1.025;
  }
  return _raum(p, raum: Raum.neu(1.3, vor: 0.012, dumpf: 0.5, samen: 998), hall: 0.30, nach: 1.0);
}

/// Madame Colette zieht einen Goldrahmen, mit Kreide, um einen Riss.
Bus _kreide(KlangZufall z) {
  final p = Float64List(_n(3.0)), rau = Filter.band(2900, q: 1.0), wand = Filter.band(640, q: 1.2);
  var ph = 0.0;
  for (final (ab, lang, a) in const [(0.05, 0.75, 0.9), (0.98, 0.42, 0.8), (1.58, 0.8, 1.0), (2.52, 0.3, 0.7)]) {
    final zug = Wanderer(z, 14);
    _stoss(p, z, ab, 0.4 * a, 0.004, Filter.band(1900, q: 0.8));
    for (var i = 0; i < _n(lang); i++) {
      final u = i / _n(lang), h = weich(u / 0.06) * weich((1 - u) / 0.1) * (0.7 + 0.5 * zug.schritt());
      ph += (118 + 40 * u) / musikRate;
      final x = z.rauschen() * (0.6 + 0.4 * math.sin(zweiPi * ph));
      p[_n(ab) + i] += a * h * (0.42 * rau.schritt(x) + 0.35 * wand.schritt(x));
    }
  }
  return _raum(p, raum: Raum.neu(1.0, vor: 0.01, dumpf: 0.5, samen: 999), hall: 0.22, nach: 0.8);
}

/// Walters Hecke bekommt einen Fußball ab. Sie raschelt nicht, sie quietscht,
/// und dann kippt sie um, im Ganzen.
Bus _hecke(KlangZufall z) {
  final p = Float64List(_n(2.7));
  _stoss(p, z, 0.02, 0.8, 0.02, Filter.band(210, q: 0.8));
  _moden(p, z, 0.02, 0.35, const [(168, 1, 0.12), (331, 0.5, 0.08)]);
  // Kunststoff auf Kunststoff: ein Quietschen, das sich nicht entscheiden kann.
  final s1 = Schwinger(0), wand = Wanderer(z, 7), kunst = Filter.band(1500, q: 1.4), matt = Filter.band(2900, q: 0.8);
  for (final (ab, lang, von, bis, a) in const [(0.12, 0.32, 760.0, 1180.0, 0.7), (0.62, 0.75, 1240.0, 540.0, 1.0)]) {
    for (var i = 0; i < _n(lang); i++) {
      final u = i / _n(lang), f = (von + (bis - von) * u) * (1 + 0.05 * wand.schritt());
      p[_n(ab) + i] += 0.30 * a * math.pow(math.sin(math.pi * u), 0.8) * (kunst.schritt(s1.saege(f)) + 0.25 * matt.schritt(z.rauschen()));
    }
  }
  _stoss(p, z, 1.45, 0.9, 0.05, Filter.band(140, q: 0.7));
  _stoss(p, z, 1.45, 0.4, 0.05, Filter.band(1900, q: 0.5));
  _stoss(p, z, 1.62, 0.3, 0.04, Filter.band(260, q: 0.7));
  return _raum(p, raum: Raum.neu(0.5, vor: 0.02, dumpf: 0.6, samen: 1001), hall: 0.12, nach: 0.4);
}

/// Neue Gummistiefel, nass: Bei jedem Schritt quietscht das Preisschild mit.
Bus _stiefel(KlangZufall z) {
  final p = Float64List(_n(2.5)), s1 = Schwinger(0), hals = Filter.band(980, q: 3), matsch = Filter.band(620, q: 0.7);
  for (var k = 0; k < 5; k++) {
    final ab = 0.05 + 0.46 * k, tief = k.isOdd ? 0.86 : 1.0;
    _stoss(p, z, ab, 0.35, 0.02, Filter.band(170, q: 0.8));
    for (var i = 0; i < _n(0.12); i++) {
      final u = i / _n(0.12);
      p[_n(ab) + i] += 0.22 * matsch.schritt(z.rauschen()) * math.sin(math.pi * u);
    }
    for (var i = 0; i < _n(0.15); i++) {
      final u = i / _n(0.15), f = tief * (640 + 520 * math.pow(u, 1.5));
      p[_n(ab + 0.14) + i] += 0.24 * hals.schritt(s1.saege(f)) * math.pow(math.sin(math.pi * u), 0.7) * (0.7 + 0.3 * math.sin(zweiPi * 47 * i / musikRate));
    }
  }
  return _raum(p, raum: Raum.neu(0.4, vor: 0.008, dumpf: 0.7, samen: 1002), hall: 0.10, nach: 0.3);
}

/// Eine ganz normale Katze: Minka schimpft leise und nimmt sich einen Maiskolben.
Bus _waschbaer(KlangZufall z) {
  final p = Float64List(_n(2.3)), s1 = Schwinger(0), mund = Filter.band(1350, q: 1.8), nase = Filter.band(2900, q: 1.5), wand = Wanderer(z, 11);
  // Ein Trillern: viele kurze Rufe, jeder fällt ein wenig.
  for (final (ab, zahl, hoch, a) in const [(0.05, 9, 620.0, 0.9), (1.05, 6, 540.0, 0.7)]) {
    for (var k = 0; k < zahl; k++) {
      final t = ab + k * 0.072, lang = 0.052;
      for (var i = 0; i < _n(lang); i++) {
        final u = i / _n(lang), f = hoch * (1.12 - 0.22 * u) * (1 + 0.04 * wand.schritt()) * (1 + 0.012 * k);
        final x = s1.saege(f) + 0.3 * z.rauschen();
        p[_n(t) + i] += 0.35 * a * math.sin(math.pi * u) * (mund.schritt(x) + 0.5 * nase.schritt(x));
      }
    }
  }
  // Der Teller, auf dem der Kuchen stand.
  for (final (t, a) in const [(0.86, 0.7), (1.72, 1.0), (1.80, 0.5)]) {
    _moden(p, z, t, 0.08 * a, const [(1420, 1, 0.09), (2830, 0.7, 0.07), (4460, 0.4, 0.04)]);
  }
  return _raum(p, raum: Raum.neu(0.4, vor: 0.012, dumpf: 0.65, samen: 1003), hall: 0.12, nach: 0.3);
}

/// Der Regen hört auf, als hätte jemand den Hahn zugedreht. Die Bäume
/// tropfen noch.
Bus _regenende(KlangZufall z) {
  const zu = 2.3;
  final p = Float64List(_n(6.2)), dach = Filter.band(900, q: 0.4), blatt = Filter.hoch(2600);
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate, h = weich(s / 0.5) * weich((zu - s) / 0.45);
    if (h > 0) p[i] = h * (0.34 * dach.schritt(z.rauschen()) + 0.13 * blatt.schritt(z.rauschen()));
  }
  void tropfen(double t, double a) {
    if (t > 5.9) return;
    final f = 620 + 900 * z.naechste();
    var ph = 0.0;
    for (var i = 0; i < _n(0.06); i++) {
      final s = i / musikRate;
      ph += f * (1 + 2.2 * s / 0.06) / musikRate;
      p[_n(t) + i] += a * math.sin(zweiPi * ph) * weich(s / 0.002) * math.exp(-s / 0.012);
    }
    _stoss(p, z, t, 0.4 * a, 0.003, Filter.band(2600, q: 0.7));
  }

  var pause = 0.10;
  for (var t = zu - 0.1; t < 5.8; t += pause * (0.5 + z.naechste())) {
    tropfen(t, 0.20 * (0.4 + 0.6 * z.naechste()));
    pause *= 1.10;
  }
  return _raum(p, raum: Raum.neu(0.8, vor: 0.012, dumpf: 0.6, samen: 1004), hall: 0.14, nach: 0.7);
}

/// Eine Bö holt sich die große blaue Plane: Es knallt wie ein Segel, dann
/// fliegt sie davon.
Bus _plane(KlangZufall z) {
  final p = Float64List(_n(4.2)), wind = Filter.band(420, q: 0.6), haut = Filter.band(1100, q: 0.5), r = RosaRauschen(z), boe = Wanderer(z, 2);
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate, h = weich(s / 0.9) * weich((4.2 - s) / 1.8);
    p[i] = 0.32 * h * (0.8 + 0.4 * boe.schritt()) * wind.schritt(r.schritt());
  }
  _stoss(p, z, 0.95, 1.0, 0.018, Filter.band(300, q: 0.5));
  _stoss(p, z, 0.95, 0.7, 0.008, Filter.band(1700, q: 0.4));
  // Flattern, das sich entfernt.
  var t = 1.12, pause = 0.075;
  for (var k = 0; t < 3.4; k++) {
    final a = math.exp(-(t - 1.1) / 0.9);
    for (var i = 0; i < _n(0.05); i++) {
      final u = i / _n(0.05);
      p[_n(t) + i] += 1.1 * a * haut.schritt(z.rauschen()) * math.pow(1 - u, 2) * weich(u / 0.05);
    }
    t += pause * (0.75 + 0.5 * z.naechste());
    pause *= 1.02;
  }
  return _raum(p, raum: Raum.neu(0.9, vor: 0.03, dumpf: 0.6, samen: 1005), hall: 0.16, nach: 0.8);
}

/// Acht Leute schlafen, und jeder klingt wie eine andere Kaffeemaschine.
Bus _schnarchen(KlangZufall z) {
  const dauer = 8.4;
  final b = Bus(_n(dauer), ring: false);
  for (final (nr, (takt, ab, f, rau, a)) in const [
    (3.6, 0.1, 62.0, 1.0, 1.0), (2.9, 0.8, 88.0, 0.7, 0.6), (3.2, 1.5, 128.0, 0.4, 0.42), (4.1, 0.4, 52.0, 1.0, 0.75), //
    (2.4, 1.1, 170.0, 0.2, 0.28), (3.0, 1.9, 104.0, 0.6, 0.45), (3.8, 1.3, 210.0, 0.0, 0.22), (2.7, 0.3, 74.0, 0.8, 0.5),
  ].indexed) {
    final p = Float64List(_n(dauer)), s1 = Schwinger(0), gaumen = Filter.band(280 + 60.0 * nr, q: 1.2), nase = Filter.band(900 + 170.0 * nr, q: 1.0), wand = Wanderer(z, 9);
    for (var t = ab; t < dauer - 2.0; t += takt) {
      for (var i = 0; i < _n(takt * 0.36); i++) {
        final u = i / _n(takt * 0.36), x = s1.saege(f * (1 + 0.25 * u + 0.10 * rau * wand.schritt()));
        p[_n(t) + i] += math.pow(math.sin(math.pi * u), 1.2) * (rau * gaumen.schritt(x) + (0.5 + 0.5 * (1 - rau)) * nase.schritt(z.rauschen() * (0.6 + 0.4 * x)));
      }
      // Ausatmen; einer pfeift dabei.
      for (var i = 0; i < _n(takt * 0.3); i++) {
        final u = i / _n(takt * 0.3), j = _n(t + takt * 0.45) + i;
        if (j < p.length) p[j] += math.sin(math.pi * u) * (0.12 * nase.schritt(z.rauschen()) + (nr == 6 ? 0.10 * math.sin(zweiPi * (1480 - 260 * u) * i / musikRate) : 0));
      }
    }
    b.mische(Probe.mono(p), 0, g: a, lage: -0.7 + 0.2 * nr);
  }
  final raum = Raum.neu(0.6, vor: 0.012, dumpf: 0.65, samen: 1006);
  return (b..addiere(raum.hall(b), 0.18))..blende(ein: 0.05, aus: 1.4);
}

/// Tareks Aufnahme aus der Nacht: Die Bienen summen im Schlaf. Dann ein
/// dumpfer Schlag, und einen Herzschlag lang sind sie still.
Bus _bienenband(KlangZufall z) {
  const dauer = 5.4, schlag = 2.3;
  final p = Float64List(_n(dauer));
  for (var k = 0; k < 12; k++) {
    final f = 218 + 34 * z.naechste(), wand = Wanderer(z, 3);
    var ph = z.naechste();
    for (var i = 0; i < p.length; i++) {
      final s = i / musikRate, still = s < schlag ? 1.0 : 1 - math.exp(-math.max(0, s - schlag - 0.7) / 0.5);
      ph += f * (1 + 0.02 * wand.schritt()) / musikRate;
      final w = zweiPi * ph;
      p[i] += 0.030 * still * (math.sin(w) + 0.5 * math.sin(2 * w) + 0.25 * math.sin(3 * w));
    }
  }
  _stoss(p, z, schlag, 0.75, 0.04, Filter.tief(170));
  _moden(p, z, schlag, 0.30, const [(92, 1, 0.22), (147, 0.6, 0.16)]);
  // Durch die Socke und auf Band.
  final band = Filter.tief(2600, q: 0.6), rausch = Filter.band(4200, q: 0.4);
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate;
    p[i] = (band.schritt(math.atan(1.5 * p[i])) + 0.020 * rausch.schritt(z.rauschen())) * weich(s / 0.05) * weich((dauer - s) / 0.7);
  }
  return _raum(p, raum: Raum.neu(0.2, vor: 0.003, dumpf: 0.8, samen: 1007), hall: 0.06, nach: 0.2);
}

/// Jutta schwimmt, sehr ordentlich, Zug um Zug. Das Becken ist so groß wie
/// ein Wohnzimmer.
Bus _schwimmen(KlangZufall z) {
  final p = Float64List(_n(6.6)), welle = Filter.band(520, q: 0.6), gischt = Filter.band(1800, q: 0.6);
  for (var k = 0; k < 4; k++) {
    final ab = 0.15 + 1.45 * k;
    for (var i = 0; i < _n(1.15); i++) {
      final u = i / _n(1.15), h = math.pow(math.sin(math.pi * math.pow(u, 0.6)), 2);
      p[_n(ab) + i] += h * (0.30 * welle.schritt(z.rauschen()) + 0.05 * gischt.schritt(z.rauschen()));
    }
    for (var j = 0; j < 9; j++) {
      final t = ab + 0.25 + 0.8 * z.naechste(), f = 330 + 480 * z.naechste(), a = 0.22 * (0.3 + 0.7 * z.naechste());
      var ph = 0.0;
      for (var i = 0; i < _n(0.07); i++) {
        final s = i / musikRate;
        ph += f * (1 + 1.4 * s / 0.07) / musikRate;
        p[_n(t) + i] += a * math.sin(zweiPi * ph) * weich(s / 0.003) * math.exp(-s / 0.018);
      }
    }
  }
  return _raum(p, raum: Raum.neu(0.7, vor: 0.014, dumpf: 0.55, samen: 1008), hall: 0.16, nach: 0.7);
}

/// Zwei Cent fallen in eine Büchse. Es klingt sehr klein.
Bus _muenze(KlangZufall z) {
  final p = Float64List(_n(1.3));
  for (final (t, a) in const [(0.02, 1.0), (0.16, 0.55), (0.26, 0.34), (0.33, 0.22), (0.38, 0.15), (0.42, 0.10), (0.45, 0.07)]) {
    _moden(p, z, t, 0.12 * a, const [(5210, 1, 0.10), (7830, 0.6, 0.07), (3120, 0.3, 0.05)]);
    _moden(p, z, t, 0.07 * a, const [(690, 1, 0.06), (1430, 0.6, 0.05)]);
  }
  return _raum(p, raum: Raum.neu(0.3, vor: 0.004, dumpf: 0.6, samen: 1009), hall: 0.12, nach: 0.3);
}

/// Rüdiger schaufelt Schnee: hinein, hoch, zur Seite.
Bus _schaufel(KlangZufall z) {
  final p = Float64List(_n(4.4)), schnee = Filter.band(2200, q: 0.5), wurf = Filter.band(1100, q: 0.6);
  for (final ab in const [0.1, 2.15]) {
    for (var i = 0; i < _n(0.55); i++) {
      final u = i / _n(0.55);
      p[_n(ab) + i] += 0.40 * schnee.schritt(z.rauschen()) * weich(u / 0.15) * math.pow(1 - u, 0.8) * (0.7 + 0.5 * z.naechste());
    }
    _moden(p, z, ab, 0.05, const [(910, 1, 0.12), (1730, 0.7, 0.09), (2890, 0.4, 0.06)]);
    for (var i = 0; i < _n(0.5); i++) {
      final u = i / _n(0.5);
      p[_n(ab + 1.05) + i] += 0.26 * wurf.schritt(z.rauschen()) * math.pow(math.sin(math.pi * u), 1.5);
    }
    _stoss(p, z, ab + 1.42, 0.45, 0.05, Filter.band(170, q: 0.6));
  }
  return _raum(p, raum: Raum.neu(0.3, vor: 0.01, dumpf: 0.85, samen: 1010), hall: 0.06, nach: 0.3);
}

/// Hilde summt vor, wie es ging: das Pausenzeichen, vier Töne, immer dieselben.
Bus _summt(KlangZufall z) => _singt(z, const [(60, 1.4, 'm'), (69, 1.4, 'm'), (65, 1.4, 'm'), (64, 3.2, 'm')], 0.42, tuer: 1500);

/// Einmal und höflich.
Bus _hupehoeflich(KlangZufall z) {
  final p = Float64List(_n(0.9)), s1 = Schwinger(0), s2 = Schwinger(0.4), hals = Filter.band(900, q: 1.2);
  for (var i = 0; i < _n(0.26); i++) {
    final s = i / musikRate, h = weich(s / 0.012) * weich((0.26 - s) / 0.03);
    p[_n(0.04) + i] = h * hals.schritt(math.atan(2.2 * (s1.saege(415) + 0.8 * s2.saege(494))));
  }
  return _raum(p, raum: Raum.neu(0.9, vor: 0.04, dumpf: 0.6, samen: 1011), hall: 0.26, nach: 0.9);
}

/// Vierzig Uhren schlagen auf die Sekunde genau zusammen: Gongs aus Draht,
/// Schalen aus Messing, eine Spieluhr und ein Kuckuck, der keine Pause lässt.
/// Vier Schläge, danach schwirrt der ganze Saal.
Bus _uhrenchor(KlangZufall z) {
  final b = Bus(_n(7.4), ring: false);
  void stelle(Float64List p, double ab, double g, double lage) {
    final q = Probe.mono(p);
    kanten(q, ein: 0.0005, aus: 0.05);
    b.mische(q, _n(ab), g: g, lage: lage);
  }

  // Jede Uhr hat ihren Ton, ihren Platz und ihre winzige Ungenauigkeit.
  const gongs = [147.0, 165.0, 175.0, 196.0, 220.0, 233.0, 262.0, 294.0, 330.0, 349.0, 392.0, 440.0];
  const schalen = [784.0, 932.0, 1047.0, 1175.0, 1319.0, 1397.0, 1568.0, 1760.0, 1865.0, 2093.0];
  for (var schlag = 0; schlag < 4; schlag++) {
    final um = 0.03 + schlag * 1.15;
    for (final (i, f) in gongs.indexed) {
      final p = Float64List(_n(2.8)), ab = 0.012 * z.naechste();
      _stoss(p, z, ab, 0.10, 0.006, Filter.tief(900));
      // Gongdraht: Der tiefste Ton ist kaum da, die Obertöne liegen schief.
      _moden(p, z, ab, 0.15, [(f, 0.5, 2.6), (f * 2.02, 1, 2.0), (f * 3.05, 0.55, 1.3), (f * 4.9, 0.3, 0.7), (f * 7.1, 0.14, 0.4)]);
      stelle(p, um, 0.5 + 0.2 * z.naechste(), -0.8 + 1.6 * i / (gongs.length - 1));
    }
    for (final (i, f) in schalen.indexed) {
      final p = Float64List(_n(1.5)), ab = 0.016 * z.naechste();
      _stoss(p, z, ab, 0.08, 0.001, Filter.hoch(4000));
      _moden(p, z, ab, 0.075, [(f, 1, 1.2), (f * 2.76, 0.5, 0.5), (f * 5.4, 0.2, 0.2)]);
      stelle(p, um, 0.34 + 0.2 * z.naechste(), 0.8 - 1.6 * i / (schalen.length - 1));
    }
  }
  // Der Kuckuck, einmal je zwei Schläge, etwas weiter hinten.
  final k = Float64List(_n(4.6));
  for (final ab in const [0.05, 2.35]) {
    for (final (um, dauer, f) in const [(0.0, 0.26, 659.0), (0.42, 0.44, 554.0)]) {
      var ph = 0.0;
      for (var i = 0; i < _n(dauer); i++) {
        final s = i / musikRate, h = weich(s / 0.022) * weich((dauer - s) / 0.05);
        ph += zweiPi * f * (1 - 0.018 * math.exp(-s / 0.018)) / musikRate;
        k[_n(ab + um) + i] += 0.26 * h * (math.sin(ph) + 0.1 * math.sin(3 * ph));
      }
    }
  }
  stelle(k, 0, 0.55, 0.35);
  b.addiere(Raum.saal().hall(b), 0.34);
  return b..blende(ein: 0.001, aus: 2.6);
}

/// Die Kirche schlägt, und es hat den ganzen Tag geschneit: drei Schläge ohne
/// Glanz, der Rest bleibt in der Watte.
Bus _kirche(KlangZufall z) {
  final p = Float64List(_n(5.6));
  for (final (i, ab) in const [0.05, 1.45, 2.85].indexed) {
    _stoss(p, z, ab, 0.22, 0.007, Filter.tief(500));
    for (final (r, a, t) in const [(0.5, 0.6, 3.4), (1.0, 0.8, 2.6), (1.19, 0.7, 2.0), (1.5, 0.24, 1.3), (2.0, 0.6, 1.3), (2.52, 0.14, 0.7), (3.0, 0.16, 0.6)]) {
      mode(p, 262 * r, 0.24 * a * (1 - 0.12 * i), t, phase: 6.28 * z.naechste(), ab: _n(ab));
    }
  }
  final watte = Filter.tief(950, q: 0.5);
  for (var i = 0; i < p.length; i++) {
    p[i] = watte.schritt(p[i]) * weich((p.length - i) / _n(2.0));
  }
  return _raum(p, raum: Raum.neu(1.3, vor: 0.03, dumpf: 0.9, samen: 961), hall: 0.35, nach: 0.7);
}

/// Die Wächteruhr am Riemen: Schlüssel hinein, halbe Drehung, und innen druckt
/// ein Rad seine Zahl. Danach zieht das Werk den Streifen weiter.
Bus _stechuhr(KlangZufall z) {
  final p = Float64List(_n(1.55));
  // Der kleine Schlüssel hängt an der Kette.
  for (final ab in const [0.02, 0.07, 0.15]) {
    _moden(p, z, ab, 0.05, const [(3900, 1, 0.09), (6100, 0.6, 0.06), (7700, 0.3, 0.04)]);
  }
  _stoss(p, z, 0.26, 0.34, 0.003, Filter.band(2300, q: 1.1));
  _moden(p, z, 0.26, 0.12, const [(520, 1, 0.06), (1340, 0.7, 0.05), (2900, 0.4, 0.03)]);
  for (var i = 0; i < 5; i++) {
    _stoss(p, z, 0.42 + i * 0.045, 0.12 + 0.03 * i, 0.0018, Filter.band(3300, q: 1.4));
  }
  // Der Druck: satt, mit Leder und Messing darum.
  _stoss(p, z, 0.70, 0.8, 0.006, Filter.tief(1200));
  _moden(p, z, 0.70, 0.36, const [(148, 1, 0.14), (310, 0.8, 0.11), (690, 0.5, 0.08), (1730, 0.3, 0.12), (2480, 0.2, 0.16)]);
  for (var i = 0; i < 9; i++) {
    _stoss(p, z, 0.92 + i * 0.05 + 0.004 * z.naechste(), 0.10 * (1 - i / 14), 0.0014, Filter.band(4300, q: 1.6));
  }
  return _raum(p, raum: Raum.zimmer(), hall: 0.18, nach: 0.4);
}

// --- Der Nachtexpress -------------------------------------------------------------

/// Der Zug fährt in eine Wehe: Die Schienenstöße werden langsamer, die Bremse
/// seufzt, etwas Weiches schiebt sich gegen die Lok, alles rutscht einen halben
/// Meter, und dann hört man zum ersten Mal, wie laut es vorher war.
Bus _zughalt(KlangZufall z) {
  const halt = 4.3;
  final p = Float64List(_n(8.2));
  // Rollen und Schienenstöße.
  final r = RosaRauschen(z), roll = Filter.tief(150), sirr = Filter.band(640, q: 0.7);
  for (var i = 0; i < _n(halt + 0.5); i++) {
    final s = i / musikRate, w = r.schritt(), v = math.max(0.0, 1 - s / (halt + 0.4));
    p[i] += (0.65 * roll.schritt(w) + 0.22 * v * sirr.schritt(w)) * math.pow(v, 0.8) * weich(s / 0.5);
  }
  var t = 0.25, takt = 0.62;
  while (t < halt - 0.2) {
    final v = 1 - t / (halt + 0.5);
    for (final d in const [0.0, 0.13]) {
      _stoss(p, z, t + d / math.max(0.35, v), 1.1 * (0.4 + 0.6 * v), 0.013, Filter.tief(700));
      _moden(p, z, t + d / math.max(0.35, v), 0.55 * (0.4 + 0.6 * v), const [(62, 1, 0.14), (131, 0.7, 0.09), (890, 0.12, 0.05)]);
    }
    t += takt;
    takt *= 1.17;
  }
  // Die Bremse: ein langes Singen, das sinkt.
  final brems = Filter.band(2100, q: 6), wackel = Wanderer(z, 7);
  var ph = 0.0;
  for (var i = 0; i < _n(2.6); i++) {
    final u = i / _n(2.6);
    ph += (1720 - 620 * u + 30 * wackel.schritt()) / musikRate;
    p[_n(1.6) + i] += 0.10 * weich(u / 0.3) * weich((1 - u) / 0.12) * (math.sin(zweiPi * ph) + 0.8 * brems.schritt(z.rauschen()));
  }
  // Das Weiche.
  final wehe = Filter.tief(420), knirsch = Filter.band(1500, q: 0.6);
  for (var i = 0; i < _n(1.1); i++) {
    final u = i / _n(1.1), w = z.rauschen();
    p[_n(halt - 0.25) + i] += math.pow(math.sin(math.pi * math.pow(u, 0.6)), 1.4) * (1.1 * wehe.schritt(w) + 0.22 * knirsch.schritt(w));
  }
  _stoss(p, z, halt, 0.7, 0.05, Filter.tief(140));
  _moden(p, z, halt, 0.5, const [(38, 1, 0.5), (57, 0.7, 0.35), (94, 0.4, 0.2)]);
  // Alles rutscht nach vorn, und die Gläser merken es zuletzt.
  final rutsch = Filter.band(900, q: 1.2);
  for (var i = 0; i < _n(0.55); i++) {
    final u = i / _n(0.55);
    p[_n(halt + 0.12) + i] += 0.24 * rutsch.schritt(z.rauschen()) * math.sin(math.pi * u) * (0.6 + 0.4 * math.sin(zweiPi * 34 * u));
  }
  _stoss(p, z, halt + 0.66, 0.4, 0.014, Filter.tief(500));
  for (var k = 0; k < 22; k++) {
    final ab = halt + 0.1 + 0.9 * math.pow(z.naechste(), 1.4), f = 2500 + 2700 * z.naechste();
    mode(p, f, 0.05 * z.naechste(), 0.14, ab: _n(ab));
    mode(p, f * 1.7, 0.02 * z.naechste(), 0.08, ab: _n(ab));
  }
  // Ein letzter Dampfstoß.
  final dampf = Filter.band(3100, q: 0.5);
  for (var i = 0; i < _n(1.7); i++) {
    final s = i / musikRate;
    p[_n(halt + 1.1) + i] += 0.13 * dampf.schritt(z.rauschen()) * weich(s / 0.12) * math.exp(-s / 0.45);
  }
  return _raum(p, raum: Raum.neu(0.6, vor: 0.008, dumpf: 0.7, samen: 1021), hall: 0.2, nach: 0.6);
}

/// Das Licht geht aus, Wagen für Wagen: sechs Schalter, jeder etwas weiter
/// weg, und mit jedem fehlt dem Brummen ein Stück.
Bus _lichtaus(KlangZufall z) {
  final p = Float64List(_n(4.2));
  const aus = [0.7, 1.12, 1.52, 1.9, 2.26, 2.6];
  for (final (k, bis) in aus.indexed) {
    var ph = 0.1 * k;
    final a = 0.085 * math.pow(0.82, k);
    for (var i = 0; i < _n(bis + 0.35); i++) {
      final s = i / musikRate, nach = math.max(0.0, s - bis);
      ph += zweiPi * 100 * (1 - 0.7 * nach) * (1 + 0.003 * k) / musikRate;
      p[i] += a * weich(s / 0.25) * math.exp(-nach / 0.07) * (math.sin(ph) + 0.6 * math.sin(2 * ph + 1) + 0.3 * math.sin(3 * ph) + 0.12 * math.sin(7 * ph));
    }
    final g = math.pow(0.74, k).toDouble();
    _stoss(p, z, bis, 0.7 * g, 0.004, Filter.tief(2600 - 330.0 * k));
    _moden(p, z, bis, 0.4 * g, const [(132, 1, 0.07), (410, 0.6, 0.05), (1180, 0.3, 0.03)]);
  }
  return _raum(p, raum: Raum.neu(1.0, vor: 0.012, dumpf: 0.6, samen: 1022), hall: 0.26, nach: 0.8);
}

/// Ein Laut aus einem kleinen Hund: Kehle, Schnauze und ein wenig Rauheit.
/// [hoehe] läuft über die Dauer, [rau] mischt Atem hinein.
void _hundelaut(Float64List p, KlangZufall z, double ab, double dauer, double a, double Function(double u) hoehe, {double rau = 0.4, double mund = 1100, double huelle = 0.8}) {
  final i0 = _n(ab), n = _n(dauer), f1 = Filter.band(mund, q: 2.2), f2 = Filter.band(mund * 2.1, q: 2.6), brust = Filter.band(mund * 0.42, q: 1.6);
  final s1 = Schwinger(z.naechste());
  for (var i = 0; i < n && i0 + i < p.length; i++) {
    final u = i / n;
    if (i & 31 == 0) {
      // Die Schnauze geht auf und wieder zu.
      final auf = 0.72 + 0.5 * math.sin(math.pi * math.pow(u, 0.7));
      f1.stimme(Filter.band(mund * auf, q: 2.2));
      f2.stimme(Filter.band(mund * 2.1 * auf, q: 2.6));
    }
    final x = s1.saege(hoehe(u) * (1 + 0.04 * rau * z.rauschen())) + rau * z.rauschen();
    p[i0 + i] += a * weich(u / 0.05) * math.pow(1 - u, huelle) * (f1.schritt(x) + 0.6 * f2.schritt(x) + 0.5 * brust.schritt(x));
  }
}

/// Dessert bellt zweimal, sehr kurz, aus einem Herd heraus.
Bus _bellen(KlangZufall z) {
  final p = Float64List(_n(1.3));
  for (final (ab, f, a) in const [(0.03, 430.0, 1.0), (0.42, 470.0, 0.8)]) {
    _hundelaut(p, z, ab, 0.16, a, (u) => f * (1 + 0.55 * math.sin(math.pi * math.min(1, 1.5 * u)) - 0.25 * u), rau: 0.7);
  }
  // Der Herd ist aus Eisen.
  _moden(p, z, 0.05, 0.05, const [(212, 1, 0.3), (347, 0.7, 0.24), (561, 0.4, 0.18)]);
  _moden(p, z, 0.44, 0.04, const [(212, 1, 0.3), (347, 0.7, 0.24)]);
  return _raum(p, raum: Raum.neu(0.4, vor: 0.005, dumpf: 0.6, samen: 1023), hall: 0.22, nach: 0.4);
}

/// Ein kleiner Hund niest dreimal, mit geschlossenen Augen. Danach schüttelt
/// er die Ohren.
Bus _hundeniesen(KlangZufall z) {
  final p = Float64List(_n(3.0)), nase = Filter.band(2300, q: 0.8), zisch = Filter.band(4600, q: 0.6);
  for (final (ab, a) in const [(0.12, 0.85), (0.72, 1.0), (1.28, 0.8)]) {
    // Kurz Luft holen.
    for (var i = 0; i < _n(0.1); i++) {
      p[_n(ab - 0.11) + i] += 0.09 * a * nase.schritt(z.rauschen()) * math.sin(math.pi * i / _n(0.1));
    }
    for (var i = 0; i < _n(0.2); i++) {
      final s = i / musikRate, w = z.rauschen();
      p[_n(ab) + i] += a * weich(s / 0.004) * math.exp(-s / 0.045) * (0.8 * nase.schritt(w) + 0.6 * zisch.schritt(w));
    }
    _hundelaut(p, z, ab, 0.09, 0.45 * a, (u) => 760 - 300 * u, rau: 0.5, mund: 1500);
  }
  // Zwei Ohren wie Servietten.
  final ohr = Filter.band(820, q: 0.8);
  for (var k = 0; k < 9; k++) {
    final ab = 1.95 + 0.062 * k;
    for (var i = 0; i < _n(0.045); i++) {
      final u = i / _n(0.045);
      p[_n(ab) + i] += 0.26 * math.sin(math.pi * (k + 1) / 10) * ohr.schritt(z.rauschen()) * math.pow(math.sin(math.pi * u), 2);
    }
    _stoss(p, z, ab + 0.02, 0.10, 0.004, Filter.band(1300, q: 1));
  }
  return _raum(p, raum: Raum.neu(0.4, vor: 0.006, dumpf: 0.7, samen: 1024), hall: 0.14, nach: 0.4);
}

/// Es winselt im Herd.
Bus _winseln(KlangZufall z) {
  final p = Float64List(_n(2.3));
  for (final (ab, d, f, a) in const [(0.05, 0.5, 900.0, 0.8), (0.75, 0.85, 980.0, 1.0)]) {
    _hundelaut(p, z, ab, d, a, (u) => f * (1 + 0.35 * math.sin(math.pi * u) - 0.2 * u) * (1 + 0.015 * math.sin(zweiPi * 7 * u * d)), rau: 0.12, mund: 1250, huelle: 0.5);
  }
  final tuer = Filter.tief(2300);
  for (var i = 0; i < p.length; i++) {
    p[i] = tuer.schritt(p[i]);
  }
  _moden(p, z, 0.08, 0.02, const [(212, 1, 0.3), (347, 0.7, 0.24)]);
  return _raum(p, raum: Raum.neu(0.4, vor: 0.005, dumpf: 0.7, samen: 1025), hall: 0.24, nach: 0.4);
}

/// Die Heizung gähnt: lang, ehrlich, und am Ende klappt ein kleines Maul zu.
Bus _hundegaehnen(KlangZufall z) {
  final p = Float64List(_n(2.4)), hauch = Filter.band(1300, q: 0.8);
  _hundelaut(p, z, 0.25, 1.05, 0.75, (u) => 520 + 520 * math.sin(math.pi * math.pow(u, 0.7)) - 160 * u, rau: 0.18, mund: 1000, huelle: 0.6);
  for (var i = 0; i < _n(1.4); i++) {
    final u = i / _n(1.4);
    p[_n(0.05) + i] += 0.16 * hauch.schritt(z.rauschen()) * math.pow(math.sin(math.pi * u), 1.5);
  }
  _stoss(p, z, 1.52, 0.28, 0.006, Filter.band(1900, q: 1.1));
  _stoss(p, z, 1.60, 0.12, 0.005, Filter.band(1500, q: 1.1));
  return _raum(p, raum: Raum.neu(0.4, vor: 0.005, dumpf: 0.7, samen: 1026), hall: 0.22, nach: 0.4);
}

/// Rubys Lied, die letzten zwei Takte, so schnell es geht. Beim Schlussakkord
/// fliegt der Hut: eine kurze Stille, und dann macht eine Teekanne „Plopp“.
Bus _klavierende(KlangZufall z) {
  const tempo = 176.0, schlag = 60 / tempo;
  final b = Bus(_n(7.2), ring: false);
  rubyspiel(b, z, hell: true, tempo: tempo, von: 16, bis: 28, hart: 0.78);
  final ende = 12 * schlag + 0.05;
  // Beide Hände, alle Finger.
  for (final (m, v) in const [(29, 0.9), (41, 0.9), (57, 0.7), (60, 0.7), (65, 0.8), (69, 0.75), (74, 0.7), (77, 0.85), (81, 0.7), (89, 0.6)]) {
    b.mische(barklavier(frequenz(m), 1.3, v, z), _n(ende + 0.004 * z.naechste()), g: 0.62, lage: ((m - 58) / 60).clamp(-0.4, 0.4).toDouble());
  }
  b.addiere(Raum.neu(0.7, vor: 0.008, dumpf: 0.6, samen: 1027).hall(b), 0.2);
  final p = Float64List(_n(1.0));
  _stoss(p, z, 0.01, 0.30, 0.012, Filter.band(500, q: 1));
  var ph = 0.0;
  for (var i = 0; i < _n(0.16); i++) {
    final s = i / musikRate;
    ph += (260 + 900 * s / 0.16) / musikRate;
    p[_n(0.05) + i] += 0.34 * math.sin(zweiPi * ph) * weich(s / 0.006) * math.exp(-s / 0.05);
  }
  _moden(p, z, 0.02, 0.10, const [(1830, 1, 0.4), (2790, 0.6, 0.3), (4100, 0.3, 0.2)]);
  b.mische(Probe.mono(p), _n(ende + 2.1), g: 0.9, lage: 0.4);
  return b..blende(ein: 0.001, aus: 0.7);
}

/// Dasselbe Lied im Dunkeln: zwei Takte, zwei Oktaven tiefer, durch die Wände
/// eines ganzen Zuges.
Bus _klavierdunkel(KlangZufall z) {
  final b = Bus(_n(9.4), ring: false);
  rubyspiel(b, z, hell: false, tempo: 62, bis: 8, hart: 0.8);
  b.filtere([() => Filter.tief(1100, q: 0.6)]);
  b.addiere(Raum.neu(1.2, vor: 0.02, dumpf: 0.8, samen: 1028).hall(b), 0.4);
  return b..blende(ein: 0.02, aus: 2.2);
}

/// Der schwarze Kasten geht auf, und achtundvierzig Uhren ticken nicht mehr
/// durch Samt.
Bus _taschenuhren(KlangZufall z) {
  final b = Bus(_n(4.6), ring: false), zu = Filter.tief(900), zuR = Filter.tief(900);
  for (var u = 0; u < 48; u++) {
    final p = Float64List(_n(4.6)), f = 2600 * math.pow(2.2, z.naechste()).toDouble(), ab = 0.2 * z.naechste(), a = 0.05 * (0.35 + 0.65 * z.naechste());
    for (var i = 0; ab + i / 5 < 4.4; i++) {
      _moden(p, z, ab + i / 5, a * (i.isEven ? 1 : 0.8), [(f, 1, 0.012), (f * 1.63, 0.5, 0.008), (f * 0.31, 0.3, 0.010)]);
    }
    b.mische(Probe.mono(p), 0, lage: -0.8 + 1.6 * u / 47);
  }
  for (var i = 0; i < b.n; i++) {
    final s = i / musikRate, auf = weich((s - 0.9) / 0.35);
    b.l[i] = (1 - auf) * 0.8 * zu.schritt(b.l[i]) + auf * b.l[i];
    b.r[i] = (1 - auf) * 0.8 * zuR.schritt(b.r[i]) + auf * b.r[i];
  }
  final deckel = Float64List(_n(0.6));
  _stoss(deckel, z, 0.01, 0.4, 0.003, Filter.band(1800, q: 1));
  _moden(deckel, z, 0.01, 0.16, const [(290, 1, 0.08), (610, 0.7, 0.06), (2300, 0.3, 0.07)]);
  b.mische(Probe.mono(deckel), _n(0.86), g: 0.7);
  return b..blende(ein: 0.05, aus: 1.2);
}

/// Das obere Bett gibt nach und sinkt zu Boden, sehr langsam, wie ein müdes
/// Kamel. Erst stößt ein Kopf dagegen.
Bus _bettsinkt(KlangZufall z) {
  final p = Float64List(_n(4.4));
  _stoss(p, z, 0.02, 0.8, 0.012, Filter.tief(700));
  _moden(p, z, 0.02, 0.4, const [(96, 1, 0.16), (188, 0.7, 0.12), (420, 0.3, 0.08)]);
  // Die Feder und das Gelenk.
  var t = 0.75;
  while (t < 3.1) {
    final u = (t - 0.75) / 2.35, a = 0.35 + 0.65 * math.sin(math.pi * math.min(1, u * 1.1));
    for (final (r, st, t60) in const [(1.0, 0.8, 0.03), (1.93, 0.6, 0.02), (3.1, 0.45, 0.014)]) {
      mode(p, (360 - 170 * u) * r, 0.24 * st * a * (0.6 + 0.4 * z.naechste()), t60, ab: _n(t), phase: 1.2);
    }
    t += 1 / (22 + 46 * u * (0.8 + 0.4 * z.naechste()));
  }
  for (var k = 0; k < 5; k++) {
    mode(p, 640 - 45.0 * k, 0.05, 0.5, ab: _n(1.0 + 0.45 * k + 0.1 * z.naechste()));
  }
  _stoss(p, z, 3.14, 0.55, 0.03, Filter.tief(300));
  _moden(p, z, 3.14, 0.34, const [(70, 1, 0.22), (121, 0.7, 0.16)]);
  final stoff = Filter.band(700, q: 0.7);
  for (var i = 0; i < _n(0.7); i++) {
    final s = i / musikRate;
    p[_n(3.14) + i] += 0.20 * stoff.schritt(z.rauschen()) * weich(s / 0.03) * math.exp(-s / 0.16);
  }
  return _raum(p, raum: Raum.neu(0.4, vor: 0.006, dumpf: 0.75, samen: 1029), hall: 0.16, nach: 0.4);
}

/// Zwei Skier und zwei Stöcke, die alle woandershin wollen. Dann gleitet
/// jemand davon.
Bus _skier(KlangZufall z) {
  final p = Float64List(_n(4.0));
  for (final (ab, a) in const [(0.02, 0.9), (0.15, 0.6), (0.36, 1.0), (0.44, 0.5), (0.72, 0.8), (0.95, 0.45), (1.02, 0.35)]) {
    final f = 1 + 0.25 * z.rauschen();
    _stoss(p, z, ab, 0.35 * a, 0.003, Filter.band(2100, q: 0.9));
    _moden(p, z, ab, 0.20 * a, [(236 * f, 1, 0.09), (655 * f, 0.8, 0.07), (1270 * f, 0.5, 0.05), (2100 * f, 0.25, 0.04)]);
  }
  final gleit = Filter.band(2400, q: 0.6), tief = Filter.band(560, q: 0.7);
  for (final (ab, d) in const [(1.35, 0.75), (2.1, 0.8), (2.85, 1.0)]) {
    for (var i = 0; i < _n(d); i++) {
      final u = i / _n(d), w = z.rauschen();
      p[_n(ab) + i] += (1 - (ab - 1.35) / 3) * math.pow(math.sin(math.pi * math.pow(u, 0.55)), 1.3) * (0.34 * gleit.schritt(w) + 0.22 * tief.schritt(w));
    }
  }
  return _raum(p, raum: Raum.neu(0.3, vor: 0.006, dumpf: 0.85, samen: 1030), hall: 0.1, nach: 0.4);
}

/// Die Tür vom Speisewagen geht auf, und eine Schneewehe fällt herein. Sie hat
/// Skier an.
Bus _schneewehe(KlangZufall z) {
  final p = Float64List(_n(4.6));
  _moden(p, z, 0.02, 0.3, const [(480, 1, 0.06), (1130, 0.6, 0.05)]);
  _stoss(p, z, 0.06, 0.4, 0.01, Filter.tief(900));
  // Der Wind kommt mit herein.
  final boe = Filter.band(520, q: 1.6), rausch = Filter.tief(900), zug = Wanderer(z, 2.4);
  for (var i = 0; i < _n(3.6); i++) {
    final s = i / musikRate, h = weich((s - 0.12) / 0.3) * weich((3.2 - s) / 1.4) * (0.75 + 0.4 * zug.schritt()), w = z.rauschen();
    if (i & 63 == 0) boe.stimme(Filter.band(520 + 160 * math.sin(2.1 * s), q: 1.6));
    p[i] += h * (0.55 * boe.schritt(w) + 0.3 * rausch.schritt(w));
  }
  // Der Schnee, und was darin steckt.
  final weichf = Filter.tief(520), pulver = Filter.band(2600, q: 0.5);
  for (var i = 0; i < _n(1.0); i++) {
    final u = i / _n(1.0), w = z.rauschen();
    p[_n(0.95) + i] += math.pow(math.sin(math.pi * math.pow(u, 0.45)), 1.3) * (1.0 * weichf.schritt(w) + 0.22 * pulver.schritt(w));
  }
  _stoss(p, z, 1.12, 0.8, 0.05, Filter.tief(170));
  for (final (ab, a) in const [(1.22, 0.8), (1.36, 0.5), (1.62, 0.7), (1.70, 0.35), (2.05, 0.3)]) {
    final f = 1 + 0.2 * z.rauschen();
    _moden(p, z, ab, 0.22 * a, [(236 * f, 1, 0.09), (655 * f, 0.8, 0.07), (1270 * f, 0.5, 0.05)]);
    _stoss(p, z, ab, 0.25 * a, 0.003, Filter.band(2000, q: 0.9));
  }
  // Und zu.
  _stoss(p, z, 3.25, 0.7, 0.014, Filter.tief(600));
  _moden(p, z, 3.25, 0.4, const [(88, 1, 0.16), (176, 0.7, 0.12), (520, 0.3, 0.07)]);
  return _raum(p, raum: Raum.neu(0.5, vor: 0.008, dumpf: 0.7, samen: 1031), hall: 0.2, nach: 0.5);
}

/// Lukas schnarcht: ein Zug ein, ein Seufzer aus. Niemand schnarcht so
/// gleichmäßig, außer er zählt mit. [pfiff] sind die Töne beim Ausatmen.
void _schnarcht(Float64List p, KlangZufall z, double ab, double takt, List<int> pfiff) {
  final gaumen = Filter.band(420, q: 1.3), nase = Filter.band(980, q: 1.1), hauch = Filter.band(1500, q: 0.7), s1 = Schwinger(0), wand = Wanderer(z, 9);
  final ein = takt * 0.46, aus = takt * 0.42;
  for (var i = 0; i < _n(ein); i++) {
    final u = i / _n(ein), x = s1.saege(58 * (1 + 0.3 * u + 0.06 * wand.schritt()));
    p[_n(ab) + i] += math.pow(math.sin(math.pi * u), 1.3) * (0.9 * gaumen.schritt(x) + 0.55 * nase.schritt(z.rauschen() * (0.35 + 0.65 * x)));
  }
  var ph = 0.0;
  for (var i = 0; i < _n(aus); i++) {
    final u = i / _n(aus), h = math.pow(math.sin(math.pi * u), 0.8);
    p[_n(ab + takt * 0.5) + i] += 0.12 * h * hauch.schritt(z.rauschen());
    if (pfiff.isEmpty) continue;
    final stelle = u * pfiff.length, k = math.min(pfiff.length - 1, stelle.floor()), t = stelle - k;
    ph += frequenz(pfiff[k]) * (1 + 0.006 * math.sin(zweiPi * 5.5 * i / musikRate)) / musikRate;
    p[_n(ab + takt * 0.5) + i] += 0.17 * h * weich(t / 0.12) * weich((1 - t) / 0.1) * (math.sin(zweiPi * ph) + 0.35 * nase.schritt(z.rauschen()));
  }
}

/// Erst wie ein Uhrwerk, dann wird es langsamer: Jemand hört zu.
Bus _schnarchkunst(KlangZufall z) {
  final p = Float64List(_n(9.6));
  var ab = 0.05;
  for (final takt in const [1.9, 1.9, 2.4, 3.2]) {
    _schnarcht(p, z, ab, takt, const []);
    ab += takt;
  }
  return _raum(p, raum: Raum.neu(0.4, vor: 0.006, dumpf: 0.75, samen: 1032), hall: 0.14, nach: 0.4);
}

/// Wirklich viel besser geworden: In der Mitte ist jetzt eine kleine Melodie,
/// und wer am Klavier zugehört hat, kennt sie.
Bus _schnarchlied(KlangZufall z) {
  final p = Float64List(_n(8.6));
  _schnarcht(p, z, 0.05, 2.1, const []);
  _schnarcht(p, z, 2.15, 2.9, const [77, 81, 84, 86]);
  _schnarcht(p, z, 5.1, 2.9, const [86, 84, 81, 77]);
  return _raum(p, raum: Raum.neu(0.4, vor: 0.006, dumpf: 0.7, samen: 1033), hall: 0.16, nach: 0.4);
}
