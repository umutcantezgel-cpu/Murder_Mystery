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
  // Der gespielte Anfang der großen Geschichte
  'schritt_nass': 5,
  'laterne_an': 3,
  'klingel_alt': 2,
  'schritte_innen': 1,
  // Die Ankunft vor jedem Fall. Bei der Kutsche ist die dritte Fassung die, in der sie freikommt; bei der Leuchtschrift ist die zweite der Moment nach dem Klopfen.
  'ankunft_kutsche': 3,
  'ankunft_lok': 1,
  'ankunft_seilbahn': 1, 'ankunft_stuetze': 1,
  'ankunft_neon': 2,
  'ankunft_party': 1,
  'ankunft_bruecke': 1,
  // Vogelfrei: was die Elster kann und was die Bahnpolizei kann.
  'vogel_taube': 2,
  'vogel_dackel': 3,
  'vogel_telegraf': 2,
  'vogel_schranke': 1,
  'vogel_lok': 1,
  'vogel_fernrohr': 1,
  'vogel_entwischt': 2,
  'schritt_kies': 5,
  'schritt_schnee': 5,
  'schritt_holz': 5,
  'schritt_sand': 5,
  'schritt_gras': 5,
  'schritt_teppich': 5,
  'tuer': 3,
  'klopfen': 2,
  'felsklopf': 2,
  'felsdrueben': 2,
  'donner': 3,
  'knall': 1,
  'scheppern': 1,
  'licht': 1,
  'wuerfel': 4,
  'streichholz': 1,
  'telefon': 1,
  'foto': 1,
  'dia': 3,
  'nadel': 2,
  'turmglocke': 1,
  'ticken': 2,
  'wecker': 1,
  // Mit eigenen Händen
  'pinsel': 4,
  'folie': 2,
  'rasten': 3,
  'stift': 4,
  'stiftsitz': 3,
  'stiftfall': 2,
  'schlossauf': 1,
  'rad': 5,
  'radfall': 2,
  'tresorauf': 1,
  'ruettel': 2,
  'riegel': 2,
  'schalter': 3,
  'schublade': 3,
  'figur': 3,
  // Das Tonbandgerät
  'bandtaste': 2,
  'bandstopp': 2,
  'spule': 1,
  // Das Funkgerät
  'morse_kurz': 1,
  'morse_lang': 1,
  // Achtundzwanzig Handlampen auf einmal, und nasses Tau
  'lampen_an': 3,
  'lampen_aus': 3,
  'tau': 3,
  // Klaviertasten und Spieluhr, je alle sechs Halbtöne (MIDI-Nummer)
  'taste_klavier_57': 1,
  'taste_klavier_63': 1,
  'taste_klavier_69': 1,
  'taste_klavier_75': 1,
  'taste_klavier_81': 1,
  'taste_klavier_87': 1,
  'taste_spieluhr_57': 1,
  'taste_spieluhr_63': 1,
  'taste_spieluhr_69': 1,
  'taste_spieluhr_75': 1,
  'taste_spieluhr_81': 1,
  'taste_spieluhr_87': 1,
  // Ein Männerchor mit geschlossenem Mund
  'taste_summen_37': 1,
  'taste_summen_43': 1,
  'taste_summen_49': 1,
  'taste_summen_55': 1,
  'taste_summen_61': 1,
  // Heizungsrohre, dieselben Tonhöhen
  'taste_rohr_57': 1,
  'taste_rohr_63': 1,
  'taste_rohr_69': 1,
  'taste_rohr_75': 1,
  'taste_rohr_81': 1,
  'taste_rohr_87': 1,
  // Gespannter Faden, dieselben Tonhöhen
  'taste_faden_57': 1,
  'taste_faden_63': 1,
  'taste_faden_69': 1,
  'taste_faden_75': 1,
  'taste_faden_81': 1,
  'taste_faden_87': 1,
  'taste_stumm': 1,
  // Die Wand mit den roten Fäden
  'nadelstich': 3,
  'zettel': 3,
  'zettel_weiter': 3,
  'walze_sitzt': 2,
  'buntstift': 6,
  'geruecht_heil': 1,
  'geruecht_halb': 1,
  'geruecht_verdreht': 1,
  'druckmaschine': 1,
  // Kurbel und Klavier.
  'taste_kino_33': 1,
  'taste_kino_39': 1,
  'taste_kino_45': 1,
  'taste_kino_51': 1,
  'taste_kino_57': 1,
  'taste_kino_63': 1,
  'taste_kino_69': 1,
  'taste_kino_75': 1,
  'taste_kino_81': 1,
  'taste_kino_87': 1,
  'taste_kino_93': 1,
  'kino_brennt': 1,
  'kino_klebt': 1,
  'kino_an': 1,
  'kino_lacht': 3,
  'kino_raunt': 2,
  'kino_staunt': 2,
  'kino_klatscht': 2,
  'gesucht_richtig': 3,
  'gesucht_weiter': 2,
  'gesucht_aus': 1,
  // Der Butler war’s!
  'boule_kies': 4,
  'boule_schnee': 3,
  'boule_klack': 5,
  'boule_sau': 3,
  'boule_sau_kies': 3,
  'boule_balken': 3,
  'boule_rollt': 3,
  'boule_hand': 3,
  'boule_schwung': 3,
  'boule_mass': 2,
  'boule_kiste': 1,
  'butler_zimmer_0': 1,
  'butler_zimmer_1': 1,
  'butler_zimmer_2': 1,
  'butler_zimmer_3': 1,
  'butler_zimmer_4': 1,
  'butler_zimmer_5': 1,
  'butler_zimmer_6': 1,
  'butler_zimmer_7': 1,
  'butler_gong': 2,
  'butler_schneller': 2,
  'butler_befehl': 3,
  'butler_gelungen': 4,
  'butler_daneben': 4,
  'butler_klirr': 3,
  'butler_torte': 2,
  'butler_tee': 2,
  'butler_loeffel': 3,
  'butler_boe': 2,
  'butler_teppich': 2,
  'butler_kette': 2,
  'butler_gericht_0': 1,
  'butler_gericht_1': 1,
  'butler_gericht_2': 1,
  'butler_gericht_3': 1,
  'butler_tanz_g_1': 1,
  'butler_tanz_g_2': 1,
  'butler_tanz_d_1': 1,
  'butler_tanz_d_2': 1,
  'butler_tanz_c_1': 1,
  'butler_tanz_c_2': 1,
  'butler_tanz_e_1': 1,
  'butler_tanz_e_2': 1,
  'butler_tanz_a_1': 1,
  'butler_tanz_a_2': 1,
  'butler_lied_66': 1,
  'butler_lied_67': 1,
  'butler_lied_69': 1,
  'butler_lied_71': 1,
  'butler_lied_72': 1,
  'butler_lied_74': 1,
  'butler_lied_76': 1,
  'butler_lied_78': 1,
  'butler_lied_79': 1,
  'butler_lied_81': 1,
  'butler_lied_83': 1,
  // „Einbruch rückwärts“
  'nacht_miau': 4,
  'nacht_ente': 4,
  'nacht_murmel': 3,
  'nacht_diele': 4,
  'nacht_huch': 3,
  'nacht_wach': 3,
  'nacht_ruhe': 3,
  'nacht_funk': 4,
  'nacht_taste': 3,
  'nacht_summ_0': 2,
  'nacht_summ_1': 2,
  'nacht_summ_2': 2,
  'nacht_rums': 3,
  'nacht_heben': 3,
  'nacht_dietrich': 4,
  'nacht_seil': 4,
  'nacht_hakt': 2,
  'nacht_laden': 2,
  'nacht_lade': 3,
  'nacht_mhm': 3,
  'nacht_hm': 3,
  'nacht_geschafft': 2,
  'nacht_kreis': 2,
  // Blinde Passagiere
  'pass_ablegen': 1,
  'pass_ankommen': 1,
  'pass_knips': 2,
  'pass_schreck': 2,
  'pass_anker': 1,
  'pass_ruder': 2,
  'pass_kartoffel': 3,
  'pass_sturm': 2,
  'pass_licht_aus': 1,
  'pass_licht_an': 1,
  'maul_umschlag': 2,
  'maul_sauber': 1,
  'maul_patzer': 2,
  'maul_laterne_eins': 1,
  'maul_laterne_zwei': 1,
  'maul_laterne_drei': 1,
  'maul_huegel': 2,
  'maul_zentrale': 1,
  // Die Stammrunde: der Wanderpokal geht über den Tisch, wird hingestellt, und jemand klatscht einmal.
  'stamm_pokal': 2,
  'stamm_pokal_steht': 2,
  'stamm_klatscht': 5,
  // Die Elstern: Fallblätter der Abfahrtstafel, Pfiff, Anfahrt, Abfahrt und Bremsen eines Dampfzugs.
  'els_klappe': 3,
  'els_tafel': 2,
  'els_pfiff': 2,
  'els_faehrt_an': 2,
  'els_faehrt_weg': 2,
  'els_bremst': 2,
  'kal_abriss': 3,
  'kal_nach': 4,
  'faden_ab': 2,
  'faden_reisst': 2,
  'karte_ab': 3,
  // Regungen im Verhör
  'regung_stuhl': 2,
  'regung_stoff': 2,
  'regung_finger': 2,
  'regung_ring': 2,
  'regung_fuss': 2,
  'regung_glas': 2,
  'regung_uhr': 2,
  'regung_geschirr': 2,
  'regung_seide': 2,
  'regung_taste': 2,
  'regung_schere': 2,
  'regung_gans': 3,
  'regung_summen': 2,
  'regung_stoppuhr': 2,
  // Bei Nacht im fremden Haus
  'muenze': 3,
  'aufhorchen': 2,
  'stock': 3,
  'diele': 2,
  'glastuer': 2,
  'gitter': 2,
  'vorhang': 2,
  'stufe': 4,
  // „Ein Koffer voll Wien“: Böden, Dinge, die von selbst klingen, Straßenbahn, Ringelspiel und umgedrehte Bänder
  'boden_kies': 4,
  'boden_laub': 4,
  'boden_blech': 4,
  'boden_nass': 4,
  'boden_teppich': 4,
  'boden_stein': 4,
  'boden_diele': 4,
  'gang_ross': 4,
  'taststock': 3,
  'eigen_ross': 2,
  'eigen_zange': 2,
  'eigen_schnalzt': 2,
  'eigen_brille': 2,
  'eigen_zeitung': 2,
  'tuer_tor': 2,
  'ding_poch': 3,
  'ding_waage': 2,
  'ding_teppichklopfer': 2,
  'sache_tick': 2,
  'sache_schirm': 4,
  'sache_schelle': 3,
  'sache_vogel': 3,
  'strab_klingel': 2,
  'strab_anfahrt': 1,
  'strab_bremse': 1,
  'strab_stoss': 2,
  'um_gang_nagel': 4,
  'um_gang_leder': 4,
  'um_gang_absatz': 4,
  'um_gang_rad': 4,
  'um_gang_gummi': 4,
  'um_taststock': 3,
  'um_boden_blech': 4,
  'um_boden_stein': 4,
  'um_eigen_brille': 2,
  'um_eigen_raeusper': 2,
  'um_eigen_summt': 2,
  'um_eigen_pfiff': 2,
  'um_eigen_bonbon': 2,
  'um_tuer_eisen': 2,
  'um_tuer_quietsch': 2,
  'um_stempel': 3,
  'um_ding_koffer': 1,
  'um_ding_kiste': 2,
  // Ohrenzeuge: Gänge, Türen, Eigenheiten und Dinge
  'gang_absatz': 4,
  'gang_stiefel': 4,
  'gang_schlappen': 4,
  'gang_gummi': 4,
  'gang_holz': 4,
  'gang_schlurf': 4,
  'gang_nagel': 4,
  'gang_barfuss': 4,
  'gang_pfote': 4,
  'gang_sandale': 4,
  'gang_leder': 4,
  'gang_sporn': 4,
  'gang_rad': 4,
  'gang_socke': 4,
  'tuer_quietsch': 2,
  'tuer_glocke': 2,
  'tuer_pendel': 2,
  'tuer_schieb': 2,
  'tuer_eisen': 2,
  'eigen_schluessel': 2,
  'eigen_reif': 2,
  'eigen_raeusper': 2,
  'eigen_pfiff': 2,
  'eigen_schnief': 2,
  'eigen_summt': 2,
  'eigen_kicher': 2,
  'eigen_kleingeld': 2,
  'eigen_deckel': 2,
  'eigen_seufzt': 2,
  'eigen_knie': 2,
  'eigen_bonbon': 2,
  'ding_lade': 1,
  'ding_koffer': 1,
  'ding_tasse': 2,
  'ding_korken': 1,
  'ding_buch': 1,
  'ding_leiter': 1,
  'ding_fenster': 1,
  'ding_kiste': 2,
  'ding_hahn': 1,
  'ding_pendel': 2,
  'ding_schnitt': 1,
  // Der Tisch des Geräuschemachers
  'tisch_kokos': 4,
  'tisch_blech': 3,
  'tisch_sellerie': 3,
  'tisch_handschuh': 3,
  'tisch_stock': 3,
  'tisch_knoechel': 4,
  'tisch_kuebel': 3,
  'tisch_lineal': 2,
  'tisch_kette': 3,
  'tisch_ballon': 3,
  'tisch_besteck': 3,
  'tisch_wanne': 3,
  'tisch_hupe': 2,
  'tisch_glocke': 2,
  'tisch_licht': 1,
  'tisch_tasche': 1,
  // Der bunte Abend
  'bunt_tusch': 2,
  'bunt_wirbel': 1,
  'bunt_schlag': 2,
  'bunt_applaus': 3,
  'bunt_jubel': 1,
  'bunt_buh': 2,
  'bunt_glueck': 2,
  'bunt_eile': 2,
  'bunt_klatsch': 3,
  'bunt_klatsch_hand': 3,
  'bunt_torte': 2,
  'bunt_vorhang_zu': 1,
  'bunt_vorhang_auf': 1,
  // Die Generalprobe: Fassung n sind n Mäuse
  'probe_pfoten': 10,
  'probe_pfoten_saal': 2,
  'probe_jubel': 1,
  'probe_husten': 2,
  // Das Haus Unruh
  'unruh_kuckuck': 1,
  'unruh_kraechz': 3,
  'unruh_aufziehen': 1,
  'unruh_drueben_fach': 2,
  'unruh_drueben_fehler': 2,
  'unruh_drueben_jubel': 1,
  // Was die Hände in den langen Kapiteln tun
  'hand_pinsel': 3,
  'hand_streichen': 3,
  'hand_kratzen': 3,
  'hand_tuch': 3,
  'hand_rad': 3,
  'hand_feder': 1,
  'hand_blatt': 1,
  'hand_schraube': 3,
  'hand_krone': 1,
  'hand_uhrdeckel': 1,
  'hand_scheit': 3,
  'hand_spaene': 2,
  'hand_feuer': 1,
  'hand_gurt': 2,
  'hand_bremse': 2,
  'hand_becher': 2,
  'hand_kiste': 2,
  'hand_porzellan': 2,
  'hand_schellen': 2,
  'hand_buecher': 2,
  'hand_eisen': 1,
  'hand_amboss': 1,
  'hand_oel': 2,
  'hand_beschlag': 2,
  'hand_nagel': 2,
  'hand_ruestung': 2,
  'hand_riemen': 2,
  'hand_schnalle': 2,
  'hand_helm': 2,
  'hand_messer': 3,
  'hand_koerner': 3,
  'hand_platsch': 2,
  'hand_zitrone': 2,
  'hand_topfdeckel': 2,
  'hand_teig': 3,
  'hand_zisch': 3,
  'hand_band': 2,
  'hand_wuff': 3,
  'hand_giesst': 2,
  'hand_ratsche': 2,
  'hand_herz': 1,
  'hand_herzton': 1,
  'hand_atem': 2,
  'hand_giemt': 2,
  'hand_magen': 2,
  // Würfelproben (musikalisch, in D)
  'erfolg': 1,
  'pech': 1,
};

/// Aufgenommene Tonhöhen der Tasten (`taste_klavier_<n>`, `taste_spieluhr_<n>`, `taste_rohr_<n>`, `taste_faden_<n>`).
const List<int> tastenMitte = [57, 63, 69, 75, 81, 87];

/// Dasselbe für das Kinoklavier (`taste_kino_<n>`): Es hat auch eine linke Hand.
const List<int> kinotastenMitte = [33, 39, 45, 51, 57, 63, 69, 75, 81, 87, 93];

/// Fünf Herren, die summen (`taste_summen_<n>`): tiefer Bass bis Tenor.
const List<int> summtastenMitte = [37, 43, 49, 55, 61];

/// Dateinamen (ohne Endung) aller Fassungen von [name].
List<String> geraeuschDateien(String name) {
  final n = geraeuschNamen[name] ?? 0;
  return n == 1 ? [name] : [for (var i = 1; i <= n; i++) '$name$i'];
}

/// Laute aus der Ferne und die Zahl ihrer Fassungen, je Datei
/// `musik/fern_<name><fassung>.ogg`.
const Map<String, int> fernNamen = {
  'kauz': 2,
  'hund': 2,
  'knarz': 3,
  'schritte': 2,
  'tuer': 2,
  'kette': 1,
  'laden': 2,
  'heizung': 2,
  'auto': 2,
  'bahn': 1,
  'pfiff': 2,
  'weiche': 2,
  'windspiel': 2,
  'kamel': 2,
  'gueterzug': 2,
  'brandung': 2,
  'palme': 2,
  'seil': 2,
  'eis': 2,
  'turm': 2,
  'pfau': 2,
  'gondel': 2,
};

/// Atmosphären aus Stimmen, gemischt mit `werkstatt/gaeste.py`, je Datei
/// `musik/<name>.ogg`.
const Set<String> gaesteNamen = {'atmo_fest', 'atmo_tafel'};

/// Geräusche für vorgelesene Szenen, je Datei `musik/<name>.ogg`.
const Set<String> szenenNamen = {'szene_flackern', 'szene_quietschen', 'szene_ruck', 'szene_poltern', 'szene_steintuer', 'szene_funk', 'szene_sandsturm', 'szene_beifall', 'szene_wind', 'szene_klimpern', 'szene_nadeln', 'szene_kuckuck', 'szene_klingel', 'szene_gong', 'szene_glas', 'szene_schere', 'szene_klick', 'szene_klirren', 'szene_gesang', 'szene_gesang_hoch', 'szene_tischglocke', 'szene_lerche', 'szene_geist', 'szene_handy', 'szene_piep', 'szene_kuechenlied', 'szene_tropfen', 'szene_pausenzeichen', 'szene_pausenband', 'szene_kessel', 'szene_schwer', 'szene_tram', 'szene_ruder', 'szene_hufe', 'szene_ofen', 'szene_motor', 'szene_pfeifen', 'szene_schirm', 'szene_sand', 'szene_ruehren', 'szene_regen', 'szene_fluegel', 'szene_schneeschritte', 'szene_dosen', 'szene_grammophon', 'szene_haengt', 'szene_knoepfe', 'szene_feldtelefon', 'szene_sturmklingel', 'szene_motorstirbt', 'szene_niesen', 'szene_brunnen', 'szene_einschenken', 'szene_schreibmaschine', 'szene_tanzfunk', 'szene_spieluhr', 'szene_bleistift', 'szene_eiskasten', 'szene_kurbel', 'szene_seil', 'szene_abgelaufen', 'szene_ausgang', 'szene_oper', 'szene_mast', 'szene_hupe', 'szene_plopp', 'szene_sieb', 'szene_teppich', 'szene_schluessel', 'szene_taube', 'szene_kreide', 'szene_hecke', 'szene_stiefel', 'szene_waschbaer', 'szene_regenende', 'szene_plane', 'szene_schnarchen', 'szene_bienenband', 'szene_schwimmen', 'szene_muenze', 'szene_schaufel', 'szene_summt', 'szene_hupehoeflich', 'szene_uhrenchor', 'szene_kirche', 'szene_stechuhr', 'szene_zughalt', 'szene_lichtaus', 'szene_bellen', 'szene_hundeniesen', 'szene_winseln', 'szene_hundegaehnen', 'szene_klavierende', 'szene_klavierdunkel', 'szene_taschenuhren', 'szene_bettsinkt', 'szene_skier', 'szene_schneewehe', 'szene_schnarchkunst', 'szene_schnarchlied', 'szene_uhrensechs', 'szene_fraese', 'szene_anfahrt', 'szene_bergpfiff', 'szene_vorbei', 'szene_einfahrt', 'szene_ladentuer', 'szene_heizrohr', 'szene_schriftkratzen', 'szene_harmonium', 'szene_zweitestrophe', 'szene_strophefern', 'szene_strassenchor', 'szene_klatschen', 'szene_triebwagen', 'szene_triebwagenan', 'szene_bahnhofsgong', 'szene_lautsprecher', 'szene_gloeckchenfort', 'szene_seilrad', 'szene_seilhalt', 'szene_dreimal', 'szene_dreimalzurueck', 'szene_streckentelefon', 'szene_gansimkasten', 'szene_gans', 'szene_huehner', 'szene_scheit', 'szene_finster', 'szene_lichtan', 'szene_uhrruck', 'szene_schneuzen',
  'szene_studioaus', 'szene_studioan', 'szene_kiesacht', 'szene_schrei', 'szene_schreischritte', 'szene_rotlicht',
  'szene_eisregen', 'szene_spikes', 'szene_dolchklick', 'szene_dolchstumm', 'szene_rueckspulen', 'szene_scherbe',
  'szene_absatzfuenf', 'szene_absatzdrei', 'szene_blechpst', 'szene_buegel', 'szene_teller', 'szene_zweimalquietsch',
  'szene_gleichtippen', 'szene_haselmaus', 'szene_nassekapelle', 'szene_glockevondover', 'szene_kuehlschrank', 'szene_pulthebt',
  'szene_klinke', 'szene_stoppuhr', 'szene_reis', 'szene_tuerwind', 'szene_husten',
  'szene_abkuehlung', 'szene_knie', 'szene_aufgelegt', 'szene_halbschlag', 'szene_kiesteller', 'szene_parkettleise',
  'szene_schildbrummt', 'szene_schildganz', 'szene_schilddrei', 'szene_flamingogong', 'szene_haemmern', 'szene_letzternagel', 'szene_dreimalflackern', 'szene_sturmtuer', 'szene_seitentuer', 'szene_abfluss', 'szene_nasserschwan', 'szene_helenaan', 'szene_helenahustet', 'szene_auge', 'szene_wandzurueck', 'szene_tassezittert', 'szene_spuleflattert', 'szene_pelikan', 'szene_moewe', 'szene_brueckenruf', 'szene_brueckezweimal', 'szene_standuhracht', 'szene_standuhrneun', 'szene_fax', 'szene_faxriss', 'szene_insbecken', 'szene_vivsklavier', 'szene_vivsganz', 'szene_vivsummt', 'szene_wagentuer', 'szene_zweiwagen', 'szene_wagenfort', 'szene_registrierkasse', 'szene_indenkaffee', 'szene_loeffelspringen', 'szene_wagenlichtaus',
  'szene_schluckauf', 'szene_pressen', 'szene_birnen', 'szene_siegelbruch', 'szene_siebenschritte', 'szene_spieluhrlangsam', 'szene_bildweg', 'szene_kiesmaus', 'szene_testton', 'szene_geburtstag', 'szene_gongsieben', 'szene_dachschnee', 'szene_kaffeemaschine', 'szene_lasterpfuetze', 'szene_viertassen',
  'szene_ping', 'szene_fahrstuhl', 'szene_klavierfaehrt', 'szene_fahrstuhlwacht', 'szene_viertakt', 'szene_dreihaende', 'szene_allesingen', 'szene_heiligabendglocken', 'szene_loeffelradio', 'szene_klingelradio', 'szene_milotreppe', 'szene_briefschlitz', 'szene_schnabel', 'szene_bushalt', 'szene_vieleloeffel', 'szene_skelett',
  // Die Kammerspiele
  'szene_blattlacht', 'szene_saallacht', 'szene_einerlacht', 'szene_vorhangschnee', 'szene_saalredet', 'szene_marliesweg', 'szene_saalwaehlt', 'szene_tutet', 'szene_saaldunkel', 'szene_saalsteht', 'szene_huestuhr', 'szene_donnerblech', 'szene_donnerfunk', 'szene_hoererschwingt', 'szene_papierrutscht', 'szene_untertasse', 'szene_theatergong', 'szene_freizeichen', 'szene_rohrdreimal', 'szene_reglerhoch', 'szene_vorhangauf', 'szene_lampefaellt', 'szene_standuhrsechs', 'szene_klavierrollt', 'szene_allerennen', 'szene_metronom',
  // Das Haus am Hang
  'szene_einton', 'szene_schiefesc', 'szene_viertoene', 'szene_klavierdeckel', 'szene_rohrpost', 'szene_rohrhinauf', 'szene_waeschewagen', 'szene_zimmerradio', 'szene_leiserjubel', 'szene_zweilachen', 'szene_schuettelt', 'szene_waehlscheibe', 'szene_viermalticken', 'szene_schniefen', 'szene_zweicent', 'szene_standuhrelf', 'szene_standuhrzwoelf', 'szene_standuhrvier',
  // Silvester auf der Tannenhöhe
  'szene_seileins', 'szene_seilzwei', 'szene_seildrei', 'szene_seilvier', 'szene_seilfuenf', 'szene_seilsechs', 'szene_seilnochmal', 'szene_seilsturm', 'szene_gondelan', 'szene_stromweg', 'szene_aggregat', 'szene_rostlacht', 'szene_stoepsel', 'szene_anderthalb', 'szene_hallodu', 'szene_dreitakte', 'szene_achtblaetter', 'szene_bandjubel', 'szene_spulehaelt', 'szene_lautsprecheratem', 'szene_siebenstuehle', 'szene_setztsich', 'szene_uhrengleich', 'szene_haken', 'szene_klappstuhl', 'szene_klappstuhlzu', 'szene_stuehlezu', 'szene_gespraecheaus', 'szene_domradio', 'szene_hundertatmen', 'szene_kartezittert', 'szene_walzerklatscht', 'szene_tuerschnee', 'szene_klatschttuer', 'szene_klatschenab', 'szene_gondelgeht', 'szene_seilhaelt', 'szene_kuchengabel', 'szene_bandschnitt', 'szene_amtsrufdrei', 'szene_amtsrufab', 'szene_seilsingt', 'szene_gondelschwankt', 'szene_lichtbraun', 'szene_kabelrollt', 'szene_hauruck', 'szene_ruckrampe', 'szene_windhoertauf', 'szene_zeigerspringt', 'szene_allemikrofone', 'szene_mitternacht', 'szene_umarmung', 'szene_dreilieder', 'szene_kerzeaus', 'szene_lichtreihum', 'szene_wunderkerze', 'szene_fragenregen', 'szene_stempelrad', 'szene_stempelab', 'szene_dritterschrank', 'szene_dreilachen', 'szene_hundertschlaf', 'szene_stempelei', 'szene_telefonstuhl', 'szene_uhrennach', 'szene_kreischt', 'szene_leerruf', 'szene_leerrufeins', 'szene_leitungatem', 'szene_fensteran', 'szene_helloyou',
  // Das zweite Buch: Heizungsrohre, Maskenball, Tauwetter.
  'szene_rohrvoegel', 'szene_rohrlangsam', 'szene_rohrfern', 'szene_bassknopf', 'szene_voegelzuzweit', 'szene_voegelganz', 'szene_schraubenschluessel', 'szene_topfleer', 'szene_pappe', 'szene_maskenab', 'szene_schneesack', 'szene_fegt', 'szene_stufenmusik', 'szene_reissverschluss', 'szene_schraubt', 'szene_zweischrauben', 'szene_krone', 'szene_rinnen', 'szene_letztertropfen', 'szene_schlittensteine', 'szene_briefauf', 'szene_alleklopfen', 'szene_tuerkette', 'szene_turmsechs', 'szene_papierfalten', 'szene_trompete', 'szene_speiche', 'szene_antrag', 'szene_zugeschlagen', 'szene_tastenleer',
  // Mai auf Parzelle dreizehn.
  'szene_gartentor', 'szene_nesselzug', 'szene_loeffelhalt', 'szene_lampedreimal', 'szene_spatenerde', 'szene_elfminuten', 'szene_torlachen', 'szene_albertgeht', 'szene_knabbert', 'szene_panzer', 'szene_karpfenkuss', 'szene_vereinsjubel', 'szene_stoppuhraus', 'szene_konradpfeift', 'szene_gartenglocke', 'szene_bienenhoch', 'szene_bienentief', 'szene_wendeschleife', 'szene_samendose', 'szene_strohkiste', 'szene_punktloch', 'szene_tassefern',
  // Der Frühzug: ein Tag am Hafen.
  'szene_lochzange', 'szene_tafelblaettert', 'szene_neunfische', 'szene_pfeffer', 'szene_kartenstaender', 'szene_lautsprecherknackt', 'szene_lautsprecheran', 'szene_giebelklappe', 'szene_kofferspringt', 'szene_spinnezieht', 'szene_lichtzweimal', 'szene_kraehenhoch', 'szene_drehstuhl', 'szene_tintetrocken', 'szene_pontonhebt', 'szene_friedakommt', 'szene_leinefest', 'szene_tellerhoch', 'szene_minutedunkel', 'szene_eihaelften', 'szene_schiffsglocke', 'szene_knotenhaelt', 'szene_frachterantwortet', 'szene_schnurrollt', 'szene_dreiklingeln', 'szene_dreivierteluhr',
  'szene_felsdreimal', 'szene_felseinmal', 'szene_felsantwort', 'szene_armlehne', 'szene_tunnel', 'szene_blechschritte', 'szene_tuersog', 'szene_ritterhand', 'szene_regalrollt', 'szene_schlossfuenf', 'szene_lampenreihe', 'szene_truheraeder', 'szene_besenstiel', 'szene_dosendeckel', 'szene_springerfaellt', 'szene_geleuchtan', 'szene_dohle', 'szene_tubaleiter', 'szene_silberhau', 'szene_aufstruempfen', 'szene_schuhean', 'szene_gurkenglas', 'szene_berglacht', 'szene_sockenbach', 'szene_gitterauf', 'szene_wringt', 'szene_vogelpause', 'szene_durchreihen', 'szene_hofklatscht', 'szene_dreiundzwanzig', 'szene_zettelwind',
  'szene_dreikurz', 'szene_drehkreuz', 'szene_oelkanne', 'szene_heckegeht', 'szene_zweizehner', 'szene_schildwendet', 'szene_rueckkopplung', 'szene_pumpenaus', 'szene_trockneraus', 'szene_fritteuseaus', 'szene_mikroaus', 'szene_treibt', 'szene_absprung', 'szene_rundflug', 'szene_fingerbeifall', 'szene_trillerpfeife', 'szene_milospringt', 'szene_tauchtauf', 'szene_milotropft', 'szene_draussenspringt', 'szene_inswasser', 'szene_falkelandet', 'szene_fuessestill', 'szene_leisten', 'szene_pfennigdose', 'szene_spind', 'szene_sprungbrett', 'szene_wespe', 'szene_hosentelefon', 'szene_falkenruf', 'szene_kassenstempel', 'szene_ruischreibt',
  // Eine Augustnacht auf dem See: Herr Müller, ein Liederkranz, eine Amsel vom Band
  'szene_maschineaus', 'szene_ohchor', 'szene_lampions', 'szene_schluesseldrei', 'szene_glasauf', 'szene_glashinab', 'szene_bootwasser', 'szene_schwanquietscht', 'szene_riemen', 'szene_bootlegtan', 'szene_deckelab', 'szene_muellerlaeuft', 'szene_tock', 'szene_glockeeinmal', 'szene_eiklopft', 'szene_klebeband', 'szene_tascheschnappt', 'szene_lachtfern', 'szene_dreitoene', 'szene_musterkoffer', 'szene_massband', 'szene_massbandlang', 'szene_uhrohr', 'szene_zweitassen', 'szene_amselzweite', 'szene_sternfaellt', 'szene_herrensingen', 'szene_laternefern', 'szene_hakenschluessel', 'szene_eierdeckel', 'szene_tischeruecken', 'szene_amselpiep', 'szene_entequakt', 'szene_pfannehaelften', 'szene_zeitungauf', 'szene_linealstrich', 'szene_deckeaus', 'szene_magnetklack', 'szene_ausdemwasser', 'szene_liedkoenigskinder', 'szene_lieduebernsee', 'szene_liedsternlein', 'szene_liedlaterne', 'szene_liedgedanken',
  // Die Schule am Lindenwall: ein Gong, ein Lachen wie Murmeln, eine Kuppel, die aufgeht
  'szene_schulgong', 'szene_kichert', 'szene_eimermurmeln', 'szene_glaslacht', 'szene_schwingtuer', 'szene_schleichfuenf', 'szene_klettverschluss', 'szene_sprossenab', 'szene_kuppelknackt', 'szene_kinderrad', 'szene_kinderklingel', 'szene_vierloeffel', 'szene_reisszwecke', 'szene_raeuspern', 'szene_giselawaechst', 'szene_heftzu', 'szene_dreistufen', 'szene_tiefluft', 'szene_haendehoch', 'szene_haelftenknistern', 'szene_koepfearme', 'szene_aquariumfern', 'szene_blattwandert', 'szene_klassedreht', 'szene_zerreisst', 'szene_dreibissen', 'szene_zettelregen', 'szene_rohrdreht', 'szene_prangesingt', 'szene_kopierzug', 'szene_linealtwang', 'szene_pingpong', 'szene_ballrollt', 'szene_elfhickser', 'szene_brotpapier', 'szene_brotdose', 'szene_kreideordnen', 'szene_teetakt', 'szene_kugelklick', 'szene_leimpinsel', 'szene_hammerluft', 'szene_leimplumps', 'szene_topfzieht', 'szene_dosestill', 'szene_becherkippt', 'szene_durcheinander', 'szene_pfeifrunde', 'szene_kreidebricht', 'szene_rohrblatt', 'szene_kuppelaechzt', 'szene_kuppelauf', 'szene_hallenlacht', 'szene_kniebeuge', 'szene_schlossrund', 'szene_fussrutscht', 'szene_pokalwackelt', 'szene_brotspringt', 'szene_globusdreht', 'szene_karteischub',
  // Das Bild ohne Rand: ein Eimer mit Talent, neununddreißig Uhren, ein altes Lachen und ein Hund mit Würsten
  'szene_dachpfanne', 'szene_eimerfaellt', 'szene_uhrenluecke', 'szene_renateeilt', 'szene_plitsch', 'szene_plitschzwei', 'szene_achtuhren', 'szene_rathausacht', 'szene_uhrraeuspert', 'szene_rathaustickt', 'szene_zwoelfkoepfe', 'szene_staffelei', 'szene_bankknarrt', 'szene_rolleauf', 'szene_ansgarlacht', 'szene_igel', 'szene_igelschlaf', 'szene_zeilereisst', 'szene_blockzettel', 'szene_durchgestrichen', 'szene_unterschrift', 'szene_unterschriftlangsam', 'szene_renatelacht', 'szene_zehnlachen', 'szene_buchplumps', 'szene_zehnschritte', 'szene_eddasummt', 'szene_saalsummt', 'szene_apfelauktion', 'szene_hammerfaellt', 'szene_ventilator', 'szene_handschuhbeifall', 'szene_tickhuepfer', 'szene_richterklopft', 'szene_hammerleise', 'szene_mappezu', 'szene_viereimer', 'szene_eineimer', 'szene_regenlaut', 'szene_vierpling', 'szene_einpling', 'szene_tastentelefon', 'szene_flurtelefon', 'szene_hustenweg', 'szene_einerhustet', 'szene_eichentuer', 'szene_einensumm', 'szene_summtab', 'szene_wagensummt', 'szene_teeglaeser', 'szene_kartenblaettern', 'szene_langeblaettern', 'szene_dreiuhrenum', 'szene_kameraklopft', 'szene_zwoelfstuehle', 'szene_kurzbeifall', 'szene_wintertonband', 'szene_dienersummt', 'szene_dienerzuende', 'szene_treppensingt', 'szene_muenzerollt', 'szene_muenzelegt', 'szene_geigewarm', 'szene_zweibleistifte', 'szene_dackelschnarcht', 'szene_duscheregnet', 'szene_hausseufzt', 'szene_modellbahn', 'szene_kesselzufrieden', 'szene_rohrwird', 'szene_dreistempel', 'szene_birnenbiss', 'szene_ofenuhr', 'szene_ofenglut', 'szene_birnedreht', 'szene_ruderhymne', 'szene_beschwerdewalzer', 'szene_festpfiff', 'szene_abendpfiff', 'szene_festgeige', 'szene_tropfenaufdema', 'szene_tropfenpause', 'szene_streichholz', 'szene_laternenkette', 'szene_marktklatscht', 'szene_radinfis', 'szene_zweibesen', 'szene_mittwochstango', 'szene_kinderjubel', 'szene_futterdose', 'szene_brunnenwalzer', 'szene_handglocke', 'szene_abgeholt', 'szene_saalruhig', 'szene_blattfaellt', 'szene_handtascheauf', 'szene_handtaschezu', 'szene_faecher', 'szene_faecherzu', 'szene_wannentelefon', 'szene_zobeltelefon', 'szene_aufdiezwei', 'szene_handschuhe', 'szene_dickesbuch', 'szene_roehrenkorb', 'szene_bandschritte', 'szene_packstroh', 'szene_apfelreibt', 'szene_lieferwagen', 'szene_eimerrueckt', 'szene_hundkette', 'szene_hundfroh', 'szene_staubfinger',
  'szene_busfort', 'szene_laternezwoelf', 'szene_laternestopp', 'szene_laterneleise', 'szene_schneetuer', 'szene_stolzegeht', 'szene_rohreknacken', 'szene_hausschuhe', 'szene_rohratmet', 'szene_rohrstumpf', 'szene_zwoelfreden', 'szene_schnarchstopp', 'szene_chrrr', 'szene_laternedreht', 'szene_druckknoepfe', 'szene_sockenlauf', 'szene_zehnleitungen', 'szene_handbreit', 'szene_handbreitzu', 'szene_klirrendesa', 'szene_tiefesa', 'szene_messingklappe', 'szene_standuhrzwei', 'szene_zollstock', 'szene_dreizehnaus', 'szene_tasserohr', 'szene_deckelplopp', 'szene_sonjalacht', 'szene_seiteglatt', 'szene_namenszug', 'szene_stiftklopft', 'szene_schneepflug', 'szene_eiszapfen', 'szene_sofaschnee', 'szene_neunstreifen', 'szene_hausklack', 'szene_gummistiefel', 'szene_fensterauf', 'szene_ersterbus', 'szene_stiftfaellt', 'szene_aushangglatt', 'szene_fernrohrdreht', 'szene_poliert', 'szene_kissenrohr', 'szene_fissummt', 'szene_stimmgabel', 'szene_radlehnt', 'szene_walterklingelt', 'szene_rohreinmal', 'szene_einunddreissig', 'szene_hundertzettel', 'szene_glashaube', 'szene_blaetternagel', 'szene_hebelzug', 'szene_zweiklack', 'szene_pfortenfenster', 'szene_uniformjacke', 'szene_staubpusten', 'szene_sesseldreht', 'szene_buechserutscht', 'szene_sonjastopp',
  // Der Dezember an den Landungsbrücken
  'szene_stiegehinauf', 'szene_siebenundzwanzig', 'szene_klappeinmal', 'szene_eisketten', 'szene_saegewerk', 'szene_schlafreden', 'szene_leerersack', 'szene_stiegepoltert', 'szene_aermelhoch', 'szene_kastenrollt', 'szene_leerung', 'szene_speicherlacht',
  'szene_lesezeichen', 'szene_farbtopf', 'szene_keksfaehrt', 'szene_buegelt', 'szene_seilschwer', 'szene_heringseimer', 'szene_westefolie', 'szene_schnallendrei', 'szene_lampenkiste', 'szene_lampenan28', 'szene_lampenaus28', 'szene_esperanza',
  'szene_hundantwortet', 'szene_friedaspringt', 'szene_flaggehoch', 'szene_eisenwand', 'szene_leinewurf', 'szene_eimerhinauf', 'szene_deckelriecht', 'szene_flockefort', 'szene_lampeda', 'szene_tonneblinkt', 'szene_megafon', 'szene_leiterherunter',
  'szene_schal', 'szene_wandvorbei', 'szene_einundvierzig', 'szene_gummiband', 'szene_walterpfeift', 'szene_bankdrei', 'szene_kinderlieder', 'szene_pfannezischt', 'szene_rucksackwecker', 'szene_tiefesc', 'szene_deckswinde', 'szene_glockeesperanza',
  'szene_kaibaum', 'szene_briefanfaenge', 'szene_rollschuhzwei', 'szene_tresorleer', 'szene_fahnenfach', 'szene_steuerrad', 'szene_vertragdurch', 'szene_fischeis', 'szene_einwortklapp',
  // Die Schokoladenfabrik
  'szene_ventilknall', 'szene_nebelpfeife', 'szene_rohrwandert', 'szene_laternenhaken', 'szene_hahnglocke', 'szene_hoftelefon', 'szene_drahtschnee', 'szene_flurzwoelf',
  'szene_spiegelboden', 'szene_praline', 'szene_spachtelwalzer', 'szene_summenklingel', 'szene_loeffelglas', 'szene_haselnuss', 'szene_gurkenbiss', 'szene_dosengluckst',
  'szene_wachloch', 'szene_tafelbricht', 'szene_tassenebenan', 'szene_klong', 'szene_torsechs', 'szene_kinderlachen', 'szene_tablettfaellt',
  'szene_kohlengrunz', 'szene_bretterhusten', 'szene_kesselpling', 'szene_ersterkratzer', 'szene_leiseeins', 'szene_leisezwei', 'szene_hohlklopfen', 'szene_sprachrohr',
  // Die gespielten Anfänge der Kapitel 2 bis 12.
  'szene_schwarzpapier', 'szene_bueste', 'szene_sendersuche_1', 'szene_sendersuche_2', 'szene_sendersuche_3', 'szene_sendersuche_4', 'szene_muster', 'szene_radioaus', 'szene_bilddreht', 'szene_zeugenwaage', 'szene_frachtschein', 'szene_inderhoehe', 'szene_bergstation', 'szene_hustenreiz_1', 'szene_hustenreiz_2', 'szene_hustenreiz_3', 'szene_bonbonmhm_1', 'szene_bonbonmhm_2', 'szene_bonbonmhm_3', 'szene_haelftenton_1', 'szene_haelftenton_2', 'szene_haelftenton_3', 'szene_haelftenton_4', 'szene_atemuhr', 'szene_atemlos', 'szene_glockegreifen', 'szene_aufblicken',
  // Zartbitter 9
  'szene_kohlenklappe', 'szene_kreidequietscht', 'szene_dreipaar', 'szene_streichholzhoeflich', 'szene_dreirohre', 'szene_klonkfern', 'szene_klonkhaus', 'szene_schmatzen', 'szene_rohrlacht', 'szene_wasserziel', 'szene_bohneteller', 'szene_scheinfrisst', 'szene_kauenstoppt', 'szene_stadtpfiff', 'szene_klonkzuletzt', 'szene_spanfeuer', 'szene_eistaut', 'szene_sternsinger', 'szene_kakaoscheibe', 'szene_ruehrholz', 'szene_neunatmen',
  // Mandelbruck gegen Kaspar Lohmann
  'szene_lappen', 'szene_lappenhalt', 'szene_nurlappen', 'szene_scheibekratzt', 'szene_heizunggrunzt', 'szene_grunztleise', 'szene_zeugegrunzt', 'szene_grunztempoert', 'szene_valentinlacht', 'szene_dreiklatscht', 'szene_zahnfaden', 'szene_tuerfliegt', 'szene_zahnplopp', 'szene_letztescheibe', 'szene_fadenstraff',
  // Die gespielten Anfänge ab Kapitel 13 und „Zartbitter 1908“
  'szene_baumnadelt', 'szene_krapfenbiss', 'szene_dachrinnen', 'szene_schneebrett', 'szene_lochtlangsam', 'szene_kassestimmt', 'szene_sternschnuppe', 'szene_geduldhorn', 'szene_dachziegel', 'szene_bushaelt', 'szene_busfaehrt', 'szene_zaehneputzen', 'szene_landungsbruecken', 'szene_schneeglocke', 'szene_schubladenhopp', 'szene_schneehaufen',
  // Die gespielten Anfänge von Ravensmoor und Nachtexpress ab Kapitel 2
  'szene_hauswaechst', 'szene_treppensitz', 'szene_lufthalten', 'szene_luftraus', 'szene_kerzeweg', 'szene_chemiekasten', 'szene_flaschesteht', 'szene_teezweimal', 'szene_schiebefenster', 'szene_tassespuelt', 'szene_katzeputzt', 'szene_butterhart', 'szene_fegtfern', 'szene_hundertgeraeusche', 'szene_heizungseufzt', 'szene_tellerquietscht', 'szene_tellerblitzt', 'szene_zugtutso', 'szene_fremderbalkon',
  // Womit der Erzähler einen Krimiabend eröffnet
  'szene_gluckst', 'szene_esel', 'szene_kuh', 'szene_uebtfloete', 'szene_pudding', 'szene_nachrichten', 'szene_nachrichtenflut', 'szene_tonnengesang', 'szene_stabdrei', 'szene_tauben', 'szene_tabletts', 'szene_walzespielt', 'szene_walzeaus', 'szene_tanzschritt', 'szene_stepptanz', 'szene_schlittenfahrt', 'szene_ruettelbett', 'szene_gameshow', 'szene_rasenmaeher', 'szene_knaecke', 'szene_kaugummi',
  // Die gespielten Anfänge von Blue Palm, Schlosskeller und Gewölbe ab Kapitel 2
  'szene_rauschzimmer', 'szene_liedweg', 'szene_kaffeehaut', 'szene_jukeboxfalsch', 'szene_waschkueche', 'szene_tintelaeuft', 'szene_allesehen', 'szene_ueberhoert', 'szene_wandkommt', 'szene_zweischweigen', 'szene_heisererwind', 'szene_ohnee', 'szene_buchtropft', 'szene_rueckblick_1', 'szene_rueckblick_2', 'szene_rueckblick_3', 'szene_schimpft', 'szene_bauchtasche', 'szene_neunzehnloeffel', 'szene_ollisteht', 'szene_brotkruste', 'szene_streuwagen', 'szene_grossgaehnt', 'szene_feuergeht', 'szene_verstummt_1', 'szene_verstummt_2', 'szene_verstummt_3', 'szene_allereden', 'szene_zugluft', 'szene_fuchsbellt', 'szene_anrufbeantworter',
  // Die gespielten Anfänge von Sendeschluss ab Kapitel 2
  'szene_ashcombe', 'szene_tasseschiebt', 'szene_stuhlpetzt', 'szene_heizluefter', 'szene_sechsschritte', 'szene_tellerlos', 'szene_bildwand', 'szene_legtauf', 'szene_passtnicht', 'szene_buegelweg', 'szene_falscherbote', 'szene_rufleise', 'szene_mundzu', 'szene_marliesrennt', 'szene_bandecke', 'szene_massbandheim', 'szene_dreinoten', 'szene_vierundzwanzig', 'szene_buerstehin', 'szene_kaffeegegangen', 'szene_gondelschlaeft', 'szene_hausschlaeft', 'szene_nichtsmehr', 'szene_tautropft', 'szene_urlaubsstempel', 'szene_ausschnittbuero', 'szene_gefaengnisglocke',
  'szene_scheibeklopf', 'szene_stiefelquietscht', 'szene_hoeflich_1', 'szene_hoeflich_2', 'szene_hoeflich_3', 'szene_hahnzu', 'szene_beckenlampe', 'szene_salatseufzt', 'szene_schnarchfilter', 'szene_schnarchmuehle', 'szene_schnarchsieb', 'szene_schnarchkanne', 'szene_zacken', 'szene_dumpferschlag', 'szene_spatzenbad', 'szene_butterreise', 'szene_tomateschlapp', 'szene_kleinemuenze', 'szene_strickmantel', 'szene_sturmabbruch', 'szene_sandlid', 'szene_kamelgross', 'szene_kamelklein', 'szene_vanille', 'szene_sternkoenigin', 'szene_knopfblick', 'szene_knopfheben', 'szene_stempelteig', 'szene_laternenseil', 'szene_sonnenbrand', 'szene_unterstreicht', 'szene_satzzu', 'szene_wuestenhochzeit', 'szene_wischlied_1', 'szene_wischlied_2', 'szene_wischlied_3', 'szene_torklavier', 'szene_schluessellochplausch_1', 'szene_schluessellochplausch_2', 'szene_schluessellochplausch_3', 'szene_toreins', 'szene_insregal', 'szene_nachttinte', 'szene_waechteruhr', 'szene_flockenfuss_1', 'szene_flockenfuss_2', 'szene_flockenfuss_3', 'szene_flockenfuss_4', 'szene_mausschlaeft', 'szene_handabdruecke', 'szene_schornsteinleer',
};

/// Akten mit eigener Musik: `musik_<akte>.ogg`, dazu die Spannungsspur
/// `musik_<akte>_spannung.ogg`, auf die Probe gleich lang, und eine ruhige
/// Fassung für die Gespräche, `musik_<akte>_ruhig.ogg`.
const Set<String> musikMitSpannung = {'schlosskeller', 'gewoelbe', 'ravensmoor', 'nachtexpress', 'blue_palm', 'sendeschluss', 'abendfrieden', 'siegel', 'zartbitter', 'maskenball'};

/// „Der Butler war’s!“: So schnell läuft die Musik in ihren vier Gängen (`spiel_butler_1` bis `_4`), in Schlägen je Minute.
/// Dazwischen dreht das Spiel die Platte ein wenig schneller oder langsamer.
const List<int> butlerGaenge = [120, 144, 172, 204];

/// Alle Stücke mit zweiter Spur: die der Akten und die Verhöre der Geschichte.
const Set<String> musikZweispurig = {...musikMitSpannung, 'spiel_jagd', 'spiel_unruh', 'spiel_gericht', 'spiel_buero', 'spiel_gesucht', 'spiel_passagiere_abend', 'spiel_maulwurf', 'spiel_stammrunde', 'spiel_elstern', 'spiel_boule', 'verhoer', 'verhoer_schloss', 'verhoer_nacht', 'verhoer_garten', 'verhoer_siegel', 'verhoer_treppe', 'verhoer_museum', 'verhoer_ruby', 'verhoer_greta', 'verhoer_wren', 'verhoer_enzo', 'verhoer_zirngibl', 'verhoer_hedda', 'verhoer_voss', 'verhoer_frank', 'verhoer_viv', 'verhoer_dale', 'verhoer_karl', 'verhoer_poldi', 'verhoer_vera', 'verhoer_falk', 'verhoer_ferdinand', 'verhoer_rosalie', 'verhoer_florentin', 'verhoer_valentin', 'verhoer_philippa', 'verhoer_kaspar', 'verhoer_fahrstuhl', 'verhoer_fluestern', 'verhoer_habicht', 'verhoer_prange', 'verhoer_igel', 'verhoer_pforte', 'verhoer_moin', 'verhoer_hering', 'live', 'ohne_schnitt', 'beschattung', 'schleichen', 'schleichen_haus', 'schleichen_sand', 'schleichen_neon', 'schleichen_schoko', 'spiel_vogelfrei', 'spiel_rueckwaerts'};

/// Stücke, die in Schichten wachsen: `musik_<name>.ogg` allein, darüber `musik_<name>_s1.ogg` bis `_s<Zahl>.ogg`,
/// alle gleich lang. Wie viele zu hören sind, sagt die Spannung von 0 bis 1.
const Map<String, int> musikSchichten = {'geschichte_auftakt': 5};

/// Was über der ersten Spur von [stueck] mitläuft, als Dateinamen. [zweispurig] sagt, ob die Spannungsspur gewünscht ist.
List<String> weitereSpuren(String stueck, {required bool zweispurig}) =>
    musikSchichten[stueck] == null ? [if (zweispurig) 'musik_${stueck}_spannung'] : [for (var i = 1; i <= musikSchichten[stueck]!; i++) 'musik_${stueck}_s$i'];

/// Lieder mit Worten: `musik_<name>_<sprache>.ogg`. Gesungen und gemischt werden sie in
/// der Werkstatt (`lied.py`), darum stehen sie nicht im Verzeichnis der Partituren.
const Set<String> liederMitWorten = {'frag_mich_nicht'};
const List<String> liedSprachen = ['de', 'en'];

/// Viertes Stück je Akte für die langen Kapitel, dazu Verhöre, die nur in einem
/// Kapitel vorkommen. Sie liegen in `nacht/` statt in `musik/`, weil nur PC und
/// Web sie mitbringen: Auf Handys zählt jedes Megabyte.
final Set<String> musikNurGross = {for (final akte in musikMitSpannung) '${akte}_nacht', 'verhoer_treppe', 'verhoer_museum', 'museum', 'verhoer_ruby', 'verhoer_greta', 'verhoer_wren', 'paris', 'bahnhof', 'verhoer_enzo', 'verhoer_zirngibl', 'verhoer_hedda', 'verhoer_voss', 'verhoer_frank', 'verhoer_viv', 'verhoer_dale', 'verhoer_karl', 'verhoer_poldi', 'verhoer_vera', 'verhoer_falk', 'verhoer_ferdinand', 'verhoer_rosalie', 'verhoer_florentin', 'verhoer_valentin', 'verhoer_philippa', 'verhoer_kaspar', 'zart_runde', 'zart_stunde', 'zart_klonk', 'schleichen_haus', 'schleichen_sand', 'schleichen_neon', 'schleichen_schoko', 'altstadt_regen', 'einer_mehr', 'verhoer_fahrstuhl', 'kammerspiele', 'verhoer_fluestern', 'donnerstag', 'verhoer_habicht', 'verhoer_prange', 'verhoer_igel', for (final l in liederMitWorten) ...[for (final s in liedSprachen) '${l}_$s'], 'hundert_stuehle', 'fuenf_leitungen', 'nachdenken', 'danach', 'ganz', 'zwei_stuehle', 'bis_mitternacht', 'tauwetter', 'haltestellen', 'unterwegs', 'fruehstueck', 'atempause', 'zwei_enden', 'geleucht', 'dreimal', 'glueck_auf', 'freibad', 'nummer_vier', 'waldmeister', 'von_hier', 'windstille', 'sechzig', 'nur_eine_decke', 'letzter_halt', 'sieben_b', 'dreizehn_sprossen', 'igel', 'achtundzwanzig_saetze', 'da_ist_er', 'alle_lachen', 'neununddreissig', 'zum_zweiten', 'freies_ende', 'alle_zehn', 'mit_mir', 'fuhre_fuenfzehn', 'vierzehn_fuhren', 'welche_zeile', 'angekommen', 'verhoer_pforte', 'ohne_absender', 'laengste_nacht', 'verhoer_moin', 'verhoer_hering', 'achtundzwanzig', 'laengsseits', 'ein_wort', 'zwoelf_karten'};

/// Atmosphären, Quellen und Szenengeräusche, die in jeder App stecken, weil die
/// neun Akten, der Fall des Tages oder die Werkzeuge sie brauchen.
const Set<String> immerDabei = {
  // Der Regen der allerersten Minute.
  'atmo_altstadt_regen',
  'atmo_buero', 'atmo_garten', 'atmo_hurrikan', 'atmo_keller', 'atmo_morgen', 'atmo_neon', 'atmo_regen', 'atmo_salon', 'atmo_schneezug', 'atmo_studio', 'atmo_wind', 'atmo_wueste', 'atmo_zug',
  'atmo_grab', 'atmo_regie', 'atmo_fest', 'atmo_tafel', 'atmo_schokolade', 'atmo_palazzo', 'atmo_kanal', 'atmo_hochwasser',
  'quelle_bienen', 'quelle_brummen', 'quelle_brunnen', 'quelle_fernseher', 'quelle_hahn', 'quelle_herd', 'quelle_jukebox', 'quelle_kamin', 'quelle_kessel', 'quelle_kuehlung', 'quelle_neon', 'quelle_regentonne', 'quelle_standuhr',
  'quelle_trockner', 'quelle_waschmaschine', 'quelle_generator', 'quelle_funk',
  'quelle_schokokessel', 'quelle_laufband', 'quelle_schokobrunnen', 'quelle_walzwerk', 'quelle_trueffel', 'quelle_torwerk', 'quelle_druckmesser',
  'quelle_walze', 'quelle_pfau', 'quelle_gondel', 'quelle_wassertor',
  'quelle_band', 'quelle_umspulen', 'quelle_rauschen', 'quelle_pfeifton', 'quelle_glas', 'quelle_faden', 'quelle_schnarchen', 'quelle_schlafatem',
  'szene_beifall', 'szene_flackern', 'szene_funk', 'szene_klimpern', 'szene_kuckuck', 'szene_nadeln', 'szene_poltern', 'szene_quietschen', 'szene_ruck', 'szene_sandsturm', 'szene_steintuer', 'szene_wind', 'szene_hufe', 'szene_glas',
};

/// Was nur in der langen Geschichte, den Beschattungen, der freien Altstadt und den
/// übrigen Spielteilen (`musik_spiel_…`) klingt. PC und Web bringen es mit, Handys holen es beim Spielen wie die
/// Stimmen der Kapitel, darum liegt es neben ihnen.
bool wirdNachgeladen(String name) => (name.startsWith('atmo_') || name.startsWith('quelle_') || name.startsWith('szene_') || name.startsWith('musik_spiel_')) && !immerDabei.contains(name);

/// Wo `<name>.ogg` unter `assets/klang/` liegt, für Musik, Einsätze,
/// Atmosphären, Quellen und Szenen. `funk_<sender>_<sprache>` ist eine Sendung
/// aus dem Peilwagen (`werkstatt/peil.py`).
String musikDatei(String name) {
  if (name.startsWith('funk_')) {
    final ende = name.lastIndexOf('_'), sprache = name.substring(ende + 1);
    return 'stimme/${sprache == 'de' ? '' : '$sprache/'}peilwagen/${name.substring(0, ende)}.ogg';
  }
  if (wirdNachgeladen(name)) return 'stimme/schauplatz/$name.ogg';
  return '${musikNurGross.contains(name.replaceFirst('musik_', '').replaceFirst('_spannung', '')) ? 'nacht' : 'musik'}/$name.ogg';
}

/// Klänge, die es für falsch aufgewickelte Bänder auch rückwärts gibt (`um_…`), mit der Zahl ihrer Fassungen.
const Map<String, int> umgedrehteNamen = {
  'gang_nagel': 4,
  'gang_leder': 4,
  'gang_absatz': 4,
  'gang_rad': 4,
  'gang_gummi': 4,
  'taststock': 3,
  'boden_blech': 4,
  'boden_stein': 4,
  'eigen_brille': 2,
  'eigen_raeusper': 2,
  'eigen_summt': 2,
  'eigen_pfiff': 2,
  'eigen_bonbon': 2,
  'tuer_eisen': 2,
  'tuer_quietsch': 2,
  'stempel': 3,
  'ding_koffer': 1,
  'ding_kiste': 2,
};
