import 'dart:math' as math;

import 'package:flutter/material.dart' hide Route;
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../app/router.dart';
import '../buero/rueckweg.dart';
import '../ermittlung/laden.dart';
import '../hotel/stand.dart';
import '../klang/geschichte.dart';
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../vierhaendig/stand.dart' show Handstand;
import '../ohrenzeuge/kisten.dart' show Kisten;
import '../passagiere/reise.dart' show Route;
import '../puppenhaus/tage.dart';
import '../stil/stil.dart';
import '../ui/als_bild.dart';
import '../butler/stand.dart';
import '../vogelfrei/stand.dart';
import 'asservate.dart';
import 'geschichte.dart';
import 'nachtradio.dart';
import 'zustellung.dart';

/// Unter diesem Namen steht im Spielstand, dass [kapitel] mit heilem Siegel gelöst ist.
String siegelTat(String kapitel) => 'siegel_$kapitel';

/// Wo ein Abzeichen herkommt. So stehen sie auf ihrer Seite beisammen.
enum Abzeichengruppe {
  geschichte,
  stadt,
  knobeln,
  ton,
  tisch;

  String titel(L l) => switch (this) {
        geschichte => l.abzeichen_gruppe_geschichte,
        stadt => l.abzeichen_gruppe_stadt,
        knobeln => l.abzeichen_gruppe_knobeln,
        ton => l.abzeichen_gruppe_ton,
        tisch => l.abzeichen_gruppe_tisch,
      };
}

/// Die Abzeichen der langen Geschichte, des Puppenhauses und der übrigen Spielteile. Fast alle ergeben sich aus dem, was gespielt ist; nur wie etwas
/// gelungen ist, merkt sich das Kapitel als Tat.
enum Abzeichen {
  schrank(Icons.lock_open_rounded, Abzeichengruppe.geschichte),
  akte(Icons.folder_special_rounded, Abzeichengruppe.geschichte),
  haelfte(Icons.contrast_rounded, Abzeichengruppe.geschichte),
  ganz(Icons.circle_rounded, Abzeichengruppe.geschichte),
  sterne(Icons.star_rounded, Abzeichengruppe.geschichte),
  himmel(Icons.auto_awesome_rounded, Abzeichengruppe.geschichte),
  verhoer(Icons.gavel_rounded, Abzeichengruppe.geschichte),
  rand(Icons.travel_explore_rounded, Abzeichengruppe.geschichte),
  hilfe(Icons.mark_email_unread_rounded, Abzeichengruppe.geschichte),
  schleichen(Icons.do_not_step_rounded, Abzeichengruppe.geschichte),
  zusammen(Icons.group_rounded, Abzeichengruppe.geschichte),
  post(Icons.local_post_office_rounded, Abzeichengruppe.geschichte),
  radio(Icons.radio_rounded, Abzeichengruppe.geschichte),
  siegel(Icons.verified_rounded, Abzeichengruppe.geschichte),
  siegelkranz(Icons.workspace_premium_rounded, Abzeichengruppe.geschichte),
  kammer(Icons.inventory_2_rounded, Abzeichengruppe.geschichte),
  ablage(Icons.all_inbox_rounded, Abzeichengruppe.geschichte),
  kreuzung(Icons.alt_route_rounded, Abzeichengruppe.geschichte),
  phantom(Icons.face_retouching_natural_rounded, Abzeichengruppe.geschichte),
  gericht(Icons.balance_rounded, Abzeichengruppe.geschichte),
  haende(Icons.handshake_rounded, Abzeichengruppe.geschichte),
  randnotiz(Icons.edit_note_rounded, Abzeichengruppe.geschichte),
  puppen(Icons.other_houses_rounded, Abzeichengruppe.knobeln),
  zimmer(Icons.light_rounded, Abzeichengruppe.knobeln),
  lichter(Icons.nightlight_round, Abzeichengruppe.knobeln),
  reihum(Icons.theater_comedy_rounded, Abzeichengruppe.knobeln),
  gaeste(Icons.menu_book_rounded, Abzeichengruppe.stadt),
  wunschlos(Icons.chair_rounded, Abzeichengruppe.stadt),
  stempler(Icons.approval_rounded, Abzeichengruppe.knobeln),
  tablett(Icons.extension_rounded, Abzeichengruppe.knobeln),
  ohren(Icons.hearing_rounded, Abzeichengruppe.ton),
  goldohr(Icons.headphones_rounded, Abzeichengruppe.ton),
  zettel(Icons.album_rounded, Abzeichengruppe.ton),
  heimweg(Icons.luggage_rounded, Abzeichengruppe.ton),
  abonnent(Icons.newspaper_rounded, Abzeichengruppe.knobeln),
  schnipsel(Icons.content_cut_rounded, Abzeichengruppe.knobeln),
  kiebitz(Icons.person_search_rounded, Abzeichengruppe.knobeln),
  donner(Icons.thunderstorm_rounded, Abzeichengruppe.ton),
  mikrofon(Icons.mic_rounded, Abzeichengruppe.ton),
  sendeschluss(Icons.radio_rounded, Abzeichengruppe.ton),
  finger(Icons.back_hand_rounded, Abzeichengruppe.ton),
  stammhoerer(Icons.today_rounded, Abzeichengruppe.ton),
  weltreise(Icons.luggage_rounded, Abzeichengruppe.ton),
  antenne(Icons.settings_input_antenna_rounded, Abzeichengruppe.ton),
  genehmigung(Icons.verified_user_rounded, Abzeichengruppe.ton),
  haeferl(Icons.coffee_rounded, Abzeichengruppe.ton),
  nachtzulage(Icons.airport_shuttle_rounded, Abzeichengruppe.ton),
  fuchsbau(Icons.radar_rounded, Abzeichengruppe.ton),
  reineke(Icons.directions_run_rounded, Abzeichengruppe.ton),
  klavier(Icons.piano_rounded, Abzeichengruppe.ton),
  buchstaben(Icons.abc_rounded, Abzeichengruppe.ton),
  lichtspiel(Icons.theaters_rounded, Abzeichengruppe.ton),
  reste(Icons.local_movies_rounded, Abzeichengruppe.ton),
  nachtwache(Icons.dark_mode_rounded, Abzeichengruppe.stadt),
  meisterdieb(Icons.key_rounded, Abzeichengruppe.stadt),
  schatten(Icons.visibility_rounded, Abzeichengruppe.stadt),
  gefallen(Icons.volunteer_activism_rounded, Abzeichengruppe.stadt),
  album(Icons.photo_camera_rounded, Abzeichengruppe.stadt),
  magnet(Icons.anchor_rounded, Abzeichengruppe.stadt),
  matt(Icons.grid_on_rounded, Abzeichengruppe.stadt),
  tagesfall(Icons.calendar_month_rounded, Abzeichengruppe.knobeln),
  portier(Icons.question_mark_rounded, Abzeichengruppe.knobeln),
  schluessel(Icons.vpn_key_rounded, Abzeichengruppe.knobeln),
  ankunft(Icons.sailing_rounded, Abzeichengruppe.knobeln),
  kartei(Icons.badge_rounded, Abzeichengruppe.knobeln),
  orkan(Icons.storm_rounded, Abzeichengruppe.knobeln),
  elster(Icons.diamond_rounded, Abzeichengruppe.knobeln),
  kursbuch(Icons.departure_board_rounded, Abzeichengruppe.knobeln),
  wartesaal(Icons.ac_unit_rounded, Abzeichengruppe.knobeln),
  gelogen(Icons.masks_rounded, Abzeichengruppe.tisch),
  zug(Icons.train_rounded, Abzeichengruppe.tisch),
  vorhang(Icons.curtains_rounded, Abzeichengruppe.tisch),
  schlagzeile(Icons.campaign_rounded, Abzeichengruppe.tisch),
  stirn(Icons.screen_rotation_rounded, Abzeichengruppe.tisch),
  grubenlicht(Icons.flashlight_on_rounded, Abzeichengruppe.tisch),
  hausfriede(Icons.door_front_door_rounded, Abzeichengruppe.tisch),
  briefpaar(Icons.mail_rounded, Abzeichengruppe.tisch),
  regal(Icons.casino_rounded, Abzeichengruppe.tisch),
  stammplatz(Icons.event_seat_rounded, Abzeichengruppe.tisch),
  hinterzimmer(Icons.sports_bar_rounded, Abzeichengruppe.tisch),
  kalenderblatt(Icons.calendar_month_rounded, Abzeichengruppe.stadt),
  finderlohn(Icons.umbrella_rounded, Abzeichengruppe.stadt),
  federn(Icons.map_rounded, Abzeichengruppe.tisch),
  haltung(Icons.notifications_active_rounded, Abzeichengruppe.knobeln),
  weste(Icons.front_hand_rounded, Abzeichengruppe.knobeln),
  dauerklingeln(Icons.all_inclusive_rounded, Abzeichengruppe.knobeln),
  empfang(Icons.dinner_dining_rounded, Abzeichengruppe.tisch),
  klatsch(Icons.back_hand_rounded, Abzeichengruppe.tisch),
  satisfaktion(Icons.shield_rounded, Abzeichengruppe.knobeln),
  rueckgabe(Icons.card_giftcard_rounded, Abzeichengruppe.tisch),
  sockenleise(Icons.do_not_step_rounded, Abzeichengruppe.tisch),
  ruecken(Icons.photo_album_rounded, Abzeichengruppe.tisch);

  const Abzeichen(this.zeichen, this.gruppe);

  final IconData zeichen;
  final Abzeichengruppe gruppe;

  /// Unter diesem Namen steht die Tat im Spielstand.
  String get tat => 'tat_$name';

  /// Wo man es sich holt.
  String get ziel => switch (this) {
        kammer || ablage || phantom => Routes.geschichteAsservate,
        kreuzung => Routes.geschichteWege,
        haende || randnotiz => Routes.geschichteRand,
        gericht => Routes.geschichteGericht,
        gaeste || wunschlos => Routes.buero,
        nachtwache || meisterdieb => Routes.einsaetze,
        schatten => Routes.beschattungen,
        gefallen || album || magnet || matt => Routes.altstadt,
        puppen || zimmer || lichter || reihum => Routes.puppenhaus,
        stempler || tablett => Routes.kabinett,
        abonnent || schnipsel || kiebitz => Routes.zeitung,
        tagesfall => Routes.tagesfall,
        portier || schluessel => Routes.hotel,
        ankunft || kartei || orkan => Routes.passagiere,
        elster || kursbuch => Routes.elstern,
        wartesaal || federn => Routes.vogelfrei,
        haltung || weste || dauerklingeln => Routes.butler,
        empfang => Routes.butlerTreffen,
        klatsch => Routes.handschuh,
        satisfaktion => '${Routes.handschuh}?club=1',
        rueckgabe || sockenleise || ruecken => Routes.rueckwaerts,
        ohren || goldohr || zettel || heimweg => Routes.ohrenzeuge,
        donner || mikrofon || sendeschluss || finger || stammhoerer || weltreise => Routes.aufSendung,
        antenne || genehmigung || haeferl || nachtzulage => Routes.peilwagen,
        fuchsbau || reineke => Routes.fuchsjagd,
        klavier || buchstaben || lichtspiel || reste => Routes.stummfilm,
        gelogen => Routes.alibi,
        zug => Routes.augenzeuge,
        vorhang => Routes.bunterabend,
        schlagzeile => Routes.geruecht,
        stirn => Routes.gesucht,
        grubenlicht => Routes.maulwurf,
        hausfriede || briefpaar => Routes.unruh,
        regal => Routes.kasse,
        stammplatz || hinterzimmer => Routes.stammrunde,
        kalenderblatt || finderlohn => Routes.heute,
        _ => Routes.geschichte,
      };

  String titel(L l) => switch (this) {
        schrank => l.abzeichen_schrank,
        akte => l.abzeichen_akte,
        haelfte => l.abzeichen_haelfte,
        ganz => l.abzeichen_ganz,
        sterne => l.abzeichen_sterne,
        himmel => l.abzeichen_himmel,
        verhoer => l.abzeichen_verhoer,
        rand => l.abzeichen_rand,
        hilfe => l.abzeichen_hilfe,
        schleichen => l.abzeichen_schleichen,
        zusammen => l.abzeichen_zusammen,
        post => l.abzeichen_post,
        radio => l.abzeichen_radio,
        siegel => l.abzeichen_siegel,
        siegelkranz => l.abzeichen_siegelkranz,
        kammer => l.abzeichen_kammer,
        ablage => l.abzeichen_ablage,
        kreuzung => l.abzeichen_kreuzung,
        phantom => l.abzeichen_phantom,
        gericht => l.abzeichen_gericht,
        haende => l.abzeichen_haende,
        randnotiz => l.abzeichen_randnotiz,
        puppen => l.abzeichen_puppen,
        zimmer => l.abzeichen_zimmer,
        lichter => l.abzeichen_lichter,
        reihum => l.abzeichen_reihum,
        gaeste => l.abzeichen_gaeste,
        wunschlos => l.abzeichen_wunschlos,
        stempler => l.abzeichen_stempler,
        tablett => l.abzeichen_tablett,
        ohren => l.abzeichen_ohren,
        goldohr => l.abzeichen_goldohr,
        zettel => l.abzeichen_zettel,
        heimweg => l.abzeichen_heimweg,
        abonnent => l.abzeichen_abonnent,
        schnipsel => l.abzeichen_schnipsel,
        kiebitz => l.abzeichen_kiebitz,
        donner => l.abzeichen_donner,
        mikrofon => l.abzeichen_mikrofon,
        sendeschluss => l.abzeichen_sendeschluss,
        finger => l.abzeichen_finger,
        stammhoerer => l.abzeichen_stammhoerer,
        weltreise => l.abzeichen_weltreise,
        antenne => l.abzeichen_antenne,
        genehmigung => l.abzeichen_genehmigung,
        haeferl => l.abzeichen_haeferl,
        nachtzulage => l.abzeichen_nachtzulage,
        fuchsbau => l.abzeichen_fuchsbau,
        reineke => l.abzeichen_reineke,
        klavier => l.abzeichen_klavier,
        buchstaben => l.abzeichen_buchstaben,
        lichtspiel => l.abzeichen_lichtspiel,
        reste => l.abzeichen_reste,
        nachtwache => l.abzeichen_nachtwache,
        meisterdieb => l.abzeichen_meisterdieb,
        schatten => l.abzeichen_schatten,
        gefallen => l.abzeichen_gefallen,
        album => l.abzeichen_album,
        magnet => l.abzeichen_magnet,
        matt => l.abzeichen_matt,
        tagesfall => l.abzeichen_tagesfall,
        portier => l.abzeichen_portier,
        schluessel => l.abzeichen_schluessel,
        ankunft => l.abzeichen_ankunft,
        kartei => l.abzeichen_kartei,
        orkan => l.abzeichen_orkan,
        elster => l.abzeichen_elster,
        kursbuch => l.abzeichen_kursbuch,
        wartesaal => l.abzeichen_wartesaal,
        federn => l.abzeichen_federn,
        haltung => l.abzeichen_haltung,
        weste => l.abzeichen_weste,
        dauerklingeln => l.abzeichen_dauerklingeln,
        empfang => l.abzeichen_empfang,
        klatsch => l.abzeichen_klatsch,
        satisfaktion => l.abzeichen_satisfaktion,
        rueckgabe => l.abzeichen_rueckgabe,
        sockenleise => l.abzeichen_sockenleise,
        ruecken => l.abzeichen_ruecken,
        gelogen => l.abzeichen_gelogen,
        zug => l.abzeichen_zug,
        vorhang => l.abzeichen_vorhang,
        schlagzeile => l.abzeichen_schlagzeile,
        stirn => l.abzeichen_stirn,
        grubenlicht => l.abzeichen_grubenlicht,
        hausfriede => l.abzeichen_hausfriede,
        briefpaar => l.abzeichen_briefpaar,
        regal => l.abzeichen_regal,
        stammplatz => l.abzeichen_stammplatz,
        hinterzimmer => l.abzeichen_hinterzimmer,
        kalenderblatt => l.abzeichen_kalenderblatt,
        finderlohn => l.abzeichen_finderlohn,
      };

  String text(L l) => switch (this) {
        schrank => l.abzeichen_schrank_text,
        akte => l.abzeichen_akte_text,
        haelfte => l.abzeichen_haelfte_text,
        ganz => l.abzeichen_ganz_text,
        sterne => l.abzeichen_sterne_text,
        himmel => l.abzeichen_himmel_text,
        verhoer => l.abzeichen_verhoer_text,
        rand => l.abzeichen_rand_text,
        hilfe => l.abzeichen_hilfe_text,
        schleichen => l.abzeichen_schleichen_text,
        zusammen => l.abzeichen_zusammen_text,
        post => l.abzeichen_post_text,
        radio => l.abzeichen_radio_text,
        siegel => l.abzeichen_siegel_text,
        siegelkranz => l.abzeichen_siegelkranz_text,
        kammer => l.abzeichen_kammer_text,
        ablage => l.abzeichen_ablage_text,
        kreuzung => l.abzeichen_kreuzung_text,
        phantom => l.abzeichen_phantom_text,
        gericht => l.abzeichen_gericht_text,
        haende => l.abzeichen_haende_text,
        randnotiz => l.abzeichen_randnotiz_text,
        puppen => l.abzeichen_puppen_text,
        zimmer => l.abzeichen_zimmer_text,
        lichter => l.abzeichen_lichter_text,
        reihum => l.abzeichen_reihum_text,
        gaeste => l.abzeichen_gaeste_text,
        wunschlos => l.abzeichen_wunschlos_text,
        stempler => l.abzeichen_stempler_text,
        tablett => l.abzeichen_tablett_text,
        ohren => l.abzeichen_ohren_text,
        goldohr => l.abzeichen_goldohr_text,
        zettel => l.abzeichen_zettel_text,
        heimweg => l.abzeichen_heimweg_text,
        abonnent => l.abzeichen_abonnent_text,
        schnipsel => l.abzeichen_schnipsel_text,
        kiebitz => l.abzeichen_kiebitz_text,
        donner => l.abzeichen_donner_text,
        mikrofon => l.abzeichen_mikrofon_text,
        sendeschluss => l.abzeichen_sendeschluss_text,
        finger => l.abzeichen_finger_text,
        stammhoerer => l.abzeichen_stammhoerer_text,
        weltreise => l.abzeichen_weltreise_text,
        antenne => l.abzeichen_antenne_text,
        genehmigung => l.abzeichen_genehmigung_text,
        haeferl => l.abzeichen_haeferl_text,
        nachtzulage => l.abzeichen_nachtzulage_text,
        fuchsbau => l.abzeichen_fuchsbau_text,
        reineke => l.abzeichen_reineke_text,
        klavier => l.abzeichen_klavier_text,
        buchstaben => l.abzeichen_buchstaben_text,
        lichtspiel => l.abzeichen_lichtspiel_text,
        reste => l.abzeichen_reste_text,
        nachtwache => l.abzeichen_nachtwache_text,
        meisterdieb => l.abzeichen_meisterdieb_text,
        schatten => l.abzeichen_schatten_text,
        gefallen => l.abzeichen_gefallen_text,
        album => l.abzeichen_album_text,
        magnet => l.abzeichen_magnet_text,
        matt => l.abzeichen_matt_text,
        tagesfall => l.abzeichen_tagesfall_text,
        portier => l.abzeichen_portier_text,
        schluessel => l.abzeichen_schluessel_text,
        ankunft => l.abzeichen_ankunft_text,
        kartei => l.abzeichen_kartei_text,
        orkan => l.abzeichen_orkan_text,
        elster => l.abzeichen_elster_text,
        kursbuch => l.abzeichen_kursbuch_text,
        wartesaal => l.abzeichen_wartesaal_text,
        federn => l.abzeichen_federn_text,
        haltung => l.abzeichen_haltung_text,
        weste => l.abzeichen_weste_text,
        dauerklingeln => l.abzeichen_dauerklingeln_text,
        empfang => l.abzeichen_empfang_text,
        klatsch => l.abzeichen_klatsch_text,
        satisfaktion => l.abzeichen_satisfaktion_text,
        rueckgabe => l.abzeichen_rueckgabe_text,
        sockenleise => l.abzeichen_sockenleise_text,
        ruecken => l.abzeichen_ruecken_text,
        gelogen => l.abzeichen_gelogen_text,
        zug => l.abzeichen_zug_text,
        vorhang => l.abzeichen_vorhang_text,
        schlagzeile => l.abzeichen_schlagzeile_text,
        stirn => l.abzeichen_stirn_text,
        grubenlicht => l.abzeichen_grubenlicht_text,
        hausfriede => l.abzeichen_hausfriede_text,
        briefpaar => l.abzeichen_briefpaar_text,
        regal => l.abzeichen_regal_text,
        stammplatz => l.abzeichen_stammplatz_text,
        hinterzimmer => l.abzeichen_hinterzimmer_text,
        kalenderblatt => l.abzeichen_kalenderblatt_text,
        finderlohn => l.abzeichen_finderlohn_text,
      };
}

/// Wie weit jedes Abzeichen ist. [kapitel] sind die Kennungen aller Kapitel in Spielfolge, [folgen] und
/// [post] die Merkmale der Radiofolgen und Zustellungen; am Ende eines Kapitels ändert sich an beiden nichts.
Map<Abzeichen, ({int da, int von})> abzeichenStand(MetaStore m, {required List<String> kapitel, List<String> folgen = const [], List<String> post = const []}) {
  final sterne = [for (final k in kapitel) ?m.ermittlungFertig(k)?.sterne];
  final akten = <String, List<String>>{};
  for (final k in kapitel) {
    final akte = k.substring(0, k.lastIndexOf('_'));
    if (akte != 'geschichte') (akten[akte] ??= []).add(k);
  }
  // Von der Akte, die am weitesten ist.
  var beste = (da: 0, von: 9);
  for (final ids in akten.values) {
    final da = ids.where((k) => m.ermittlungFertig(k) != null).length;
    if (da * beste.von > beste.da * ids.length) beste = (da: da, von: ids.length);
  }
  final gesiegelt = kapitel.where((k) => m.geschichteGetan(siegelTat(k))).length;
  final halb = (kapitel.length / 2).ceil(), stadt = m.altstadt;
  ({int da, int von}) tat(Abzeichen a) => (da: m.geschichteGetan(a.tat) ? 1 : 0, von: 1);
  ({int da, int von}) zahl(int da, int von) => (da: math.min(da, von), von: von);
  return {
    for (final a in Abzeichen.values)
      a: switch (a) {
        Abzeichen.schrank => zahl(sterne.length, 1),
        Abzeichen.akte => beste,
        Abzeichen.haelfte => zahl(sterne.length, halb),
        Abzeichen.ganz => zahl(sterne.length, kapitel.length),
        Abzeichen.sterne => zahl(sterne.where((s) => s == 3).length, 1),
        Abzeichen.himmel => zahl(sterne.fold(0, (x, s) => x + s), 100),
        Abzeichen.post => zahl(post.where(m.geschichteGetan).length, 10),
        Abzeichen.radio => zahl(folgen.where(m.geschichteGetan).length, math.max(1, folgen.length)),
        Abzeichen.siegel => zahl(gesiegelt, 1),
        Abzeichen.siegelkranz => zahl(gesiegelt, 20),
        Abzeichen.kammer => zahl(Asservate.gefunden(m), 300),
        Abzeichen.kreuzung => zahl(m.doppelteWege, 10),
        Abzeichen.puppen => zahl(m.naechte.length, 10),
        // Sechs Häuser zu sechzehn Nächten; die Nächte der Tage zählen hier nicht mit.
        Abzeichen.zimmer => zahl(m.naechte.keys.where((k) => !k.startsWith('tag.')).length, 96),
        Abzeichen.lichter => m.geschichteGetan(a.tat) ? (da: 7, von: 7) : zahl(Nachtkalender.serie(m.naechte), 7),
        Abzeichen.gaeste => zahl((m.buero['besucht'] as Map?)?.length ?? 0, 25),
        Abzeichen.wunschlos => zahl((m.buero['wuensche'] as List?)?.length ?? 0, 12),
        Abzeichen.stempler => zahl(m.kabinett.stempel.values.where((g) => g == 3).length, 50),
        Abzeichen.tablett => zahl(m.kabinett.tageFertig, 10),
        Abzeichen.ohren => zahl(m.baender.length, 10),
        Abzeichen.goldohr => zahl(m.baender.values.where((s) => s == 4).length, 10),
        // Acht Kisten zu sechs Bändern; die Bänder der Tage zählen hier nicht mit.
        Abzeichen.zettel => zahl(m.baender.keys.where((k) => !k.startsWith('tag.') && !Kisten.koffer.contains(k.split('.').first)).length, 48),
        Abzeichen.heimweg => zahl(m.baender.keys.where((k) => Kisten.koffer.contains(k.split('.').first)).length, 48),
        Abzeichen.abonnent => zahl(m.zeitung.ganzGelesen, 10),
        Abzeichen.schnipsel => zahl(m.zeitung.schnipsel.length, 25),
        Abzeichen.kiebitz => zahl(m.zeitung.krimisRichtig, 5),
        Abzeichen.donner => zahl(m.sendungen.length, 1),
        Abzeichen.mikrofon => zahl(m.sendungen.values.where((s) => s == 4).length, 3),
        Abzeichen.sendeschluss => zahl(m.sendungen.length, 10),
        Abzeichen.weltreise => zahl(m.sendungen.length, 20),
        Abzeichen.antenne => zahl(m.peilungen.keys.where((k) => !k.startsWith('jagd.')).length, 1),
        Abzeichen.genehmigung => zahl(m.peilurteile.values.where((u) => u == 'genehmigt').length, 7),
        Abzeichen.haeferl => zahl(m.peilungen.containsKey('nacht.16') ? 1 : 0, 1),
        Abzeichen.nachtzulage => zahl(m.losePeilungen, 25),
        Abzeichen.fuchsbau => zahl(m.peilungen.keys.where((k) => k.startsWith('jagd.')).length, 10),
        Abzeichen.reineke => zahl(m.fluchten, 5),
        Abzeichen.klavier => zahl(m.kino.fertig, 1),
        Abzeichen.buchstaben => zahl(m.kino.fertig, 12),
        Abzeichen.lichtspiel => zahl([for (var i = 1; i <= 12; i++) if (m.kino.sterne(i) == 3) i].length, 12),
        Abzeichen.reste => zahl(m.kino.restefilme, 25),
        Abzeichen.finger => zahl(m.uebungRekord, 50),
        Abzeichen.stammhoerer => zahl(m.kurzkrimisGeloest, 20),
        Abzeichen.nachtwache => zahl(m.einsaetzeFertig, 10),
        Abzeichen.meisterdieb => zahl(m.einsaetzeGlatt, 12),
        Abzeichen.schatten => zahl(m.beschattungen, 10),
        Abzeichen.gefallen => zahl((stadt?['erledigt'] as List?)?.length ?? 0, 20),
        Abzeichen.album => zahl((stadt?['motive'] as List?)?.length ?? 0, 40),
        Abzeichen.magnet => zahl(((stadt?['kanal'] as Map?)?['gefunden'] as List?)?.length ?? 0, 25),
        Abzeichen.matt => zahl(((stadt?['schach'] as Map?)?['bilanz'] as Map? ?? const {}).values.fold(0, (n, b) => n + ((b as List).firstOrNull as int? ?? 0)), 1),
        Abzeichen.tagesfall => zahl(m.tagesfaelleGeloest, 15),
        Abzeichen.portier => zahl(m.hotel.geloest, 12),
        Abzeichen.schluessel => zahl([for (var i = 1; i <= Hotelstand.zimmer; i++) if (m.hotel.sterne(i) > 0) i].length, Hotelstand.zimmer),
        Abzeichen.ankunft => zahl(m.passagiere.geschafft, 1),
        Abzeichen.kartei => zahl(m.passagiere.kartei.length, 25),
        Abzeichen.orkan => zahl([for (final r in Route.values) m.passagiere.wind(r)].fold(0, math.max), 12),
        Abzeichen.elster => zahl(m.elstern.gefasst, 10),
        Abzeichen.kursbuch => zahl(m.elstern.kapitel, 10),
        Abzeichen.wartesaal => zahl([for (var i = 0; i < Vogelstand.abendzahl; i++) if (m.vogelfrei.sterneFuer(i) > 0) i].length, Vogelstand.abendzahl),
        Abzeichen.haltung => zahl(m.butler.abend, Butlerstand.abendzahl),
        Abzeichen.weste => zahl([for (var i = 0; i < Butlerstand.abendzahl; i++) if (m.butler.sterneFuer(i) == 3) i].length, 6),
        Abzeichen.dauerklingeln => zahl(m.butler.rekord, 40),
        Abzeichen.empfang => zahl(m.butler.empfaenge, 3),
        Abzeichen.klatsch => zahl(m.handschuh.freunde, 1),
        Abzeichen.satisfaktion => zahl(m.handschuh.besiegte, 12),
        Abzeichen.rueckgabe => zahl(m.rueckwaerts.geschafft, 12),
        Abzeichen.sockenleise => zahl(m.rueckwaerts.stille, 10),
        Abzeichen.ruecken => zahl(m.rueckwaerts.maenner, 12),
        Abzeichen.federn => zahl(math.min(5, m.vogelfrei.alsElster) + math.min(5, m.vogelfrei.alsPolizei), 10),
        Abzeichen.gelogen => zahl(m.alibi.spiele, 5),
        Abzeichen.zug => zahl(m.augenzeuge.tage, 7),
        Abzeichen.vorhang => zahl(m.bunterabend.abende, 5),
        Abzeichen.schlagzeile => zahl(m.geruecht.spiele, 5),
        Abzeichen.stirn => zahl(m.gesucht.spiele, 10),
        Abzeichen.grubenlicht => zahl(m.maulwurf.laterne, 3),
        Abzeichen.hausfriede => zahl(m.unruh.geschafft, 24),
        Abzeichen.briefpaar => zahl(m.unruh.briefhaelften, 48),
        Abzeichen.regal => zahl([m.alibi.spiele, m.augenzeuge.spiele, m.bunterabend.abende, m.geruecht.spiele, m.gesucht.spiele, m.maulwurf.spiele, m.unruh.geschafft, m.vogelfrei.runden, m.butler.runden + m.butler.empfaenge, m.geschichteGetan(Abzeichen.reihum.tat) ? 1 : 0].where((n) => n > 0).length, 8),
        Abzeichen.stammplatz => zahl(m.stammrunde.runden.length, 10),
        Abzeichen.hinterzimmer => zahl(m.stammrunde.lauf.geschafft.length, 24),
        Abzeichen.kalenderblatt => zahl(m.kalender.blaetter, 7),
        Abzeichen.finderlohn => zahl(m.kalender.richtig.length, 24),
        Abzeichen.haende => zahl(m.haende.zahl, 10),
        Abzeichen.randnotiz => zahl(m.haende.zahl, Handstand.alle),
        _ => tat(a),
      },
  };
}

/// Was schon verliehen ist.
Set<Abzeichen> verlieheneAbzeichen(MetaStore m, List<String> kapitel) => {
      for (final MapEntry(:key, :value) in abzeichenStand(m, kapitel: kapitel).entries)
        if (value.da >= value.von) key,
    };

/// Die drei, denen am wenigsten fehlt. Wer noch gar nichts angefangen hat, bekommt drei leichte zum Einstieg.
List<Abzeichen> fastGeschafft(Map<Abzeichen, ({int da, int von})> stand) {
  final offen = [
    for (final MapEntry(:key, :value) in stand.entries)
      if (value.da > 0 && value.da < value.von) (a: key, teil: value.da / value.von),
  ]..sort((a, b) => b.teil == a.teil ? a.a.index - b.a.index : b.teil.compareTo(a.teil));
  final leicht = const [Abzeichen.schrank, Abzeichen.ankunft, Abzeichen.donner, Abzeichen.matt, Abzeichen.antenne, Abzeichen.klavier].where((a) => stand[a]!.da < stand[a]!.von);
  return {...offen.map((o) => o.a), ...leicht}.take(3).toList();
}

/// Was [tun] an Abzeichen bringt, die von keinem Kapitel abhängen.
/// Wer das aufruft, zeigt sie auch selbst; die kleine Meldung am Rand kommt dafür nicht noch einmal.
Set<Abzeichen> neueAbzeichen(MetaStore m, VoidCallback tun) {
  final vorher = verlieheneAbzeichen(m, const []);
  tun();
  final neu = verlieheneAbzeichen(m, const []).difference(vorher);
  m.merkeGemeldet(neu.map((a) => a.name));
  return neu;
}

/// Eine Zeile je Abzeichen, das gerade dazugekommen ist.
class AbzeichenZeilen extends StatelessWidget {
  const AbzeichenZeilen(this.neu, {super.key});
  final Set<Abzeichen> neu;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), breit = MRahmen.doppelseite(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final a in neu)
          Padding(
            padding: const EdgeInsets.only(bottom: MMass.s16),
            child: Row(
              children: [
                Dienstmarke(a, da: true, groesse: breit ? 84 : 66),
                const SizedBox(width: MMass.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.abzeichen_neu, style: s.marke.copyWith(fontSize: breit ? 17 : 14)),
                      Text(a.titel(l), style: s.ueberschrift.copyWith(fontSize: breit ? 28 : 22, height: 1.1)),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Die Marke selbst: ein zehnzackiger Stern aus Messing, matt und dunkel, solange er fehlt.
class Dienstmarke extends StatelessWidget {
  const Dienstmarke(this.abzeichen, {super.key, required this.da, this.groesse = 96});

  final Abzeichen abzeichen;
  final bool da;
  final double groesse;

  @override
  Widget build(BuildContext context) => SizedBox.square(
        dimension: groesse,
        child: AlsBild(
          rand: groesse * 0.12,
          child: CustomPaint(
            painter: _Marke(da: da, signal: MFarben.von(context).signal),
            child: Icon(abzeichen.zeichen, size: groesse * 0.34, color: da ? const Color(0xFFFFF3D0) : const Color(0x66F1E9D6)),
          ),
        ),
      );
}

class _Marke extends CustomPainter {
  const _Marke({required this.da, required this.signal});

  final bool da;
  final Color signal;

  @override
  void paint(Canvas canvas, Size size) {
    final m = size.center(Offset.zero), r = size.shortestSide / 2;
    final stern = Path();
    const zacken = 10;
    for (var i = 0; i < zacken * 2; i++) {
      final w = -math.pi / 2 + i * math.pi / zacken, d = i.isEven ? r * 0.97 : r * 0.76;
      final p = m + Offset(math.cos(w), math.sin(w)) * d;
      i == 0 ? stern.moveTo(p.dx, p.dy) : stern.lineTo(p.dx, p.dy);
    }
    stern.close();
    final feld = Rect.fromCircle(center: m, radius: r);
    if (!da) {
      canvas
        ..drawPath(stern, Paint()..color = const Color(0x40000000))
        ..drawPath(stern, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.6..color = const Color(0x55F1E9D6))
        ..drawCircle(m, r * 0.52, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.2..color = const Color(0x40F1E9D6));
      return;
    }
    canvas
      ..drawShadow(stern, Colors.black, r * 0.14, false)
      ..drawPath(stern, Paint()..shader = const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFFFE9A8), Color(0xFFD79A33), Color(0xFF8A5716), Color(0xFFE9BC5C)], stops: [0, 0.42, 0.72, 1]).createShader(feld))
      ..drawPath(stern, Paint()..style = PaintingStyle.stroke..strokeWidth = r * 0.03..color = const Color(0xFF5E3A0C));
    // Jeder Zacken fängt das Licht auf einer Seite.
    for (var i = 0; i < zacken; i++) {
      final w = -math.pi / 2 + i * 2 * math.pi / zacken;
      Offset an(double winkel, double d) => m + Offset(math.cos(winkel), math.sin(winkel)) * d;
      final schatten = Path()..addPolygon([m, an(w, r * 0.97), an(w + math.pi / zacken, r * 0.76)], true);
      canvas.drawPath(schatten, Paint()..color = const Color(0x2E3A1E00));
    }
    canvas
      ..drawCircle(m, r * 0.56, Paint()..color = const Color(0xFF6B430F))
      ..drawCircle(m, r * 0.52, Paint()..shader = RadialGradient(center: const Alignment(-0.3, -0.4), colors: [Color.lerp(signal, Colors.white, 0.18)!, signal, Color.lerp(signal, Colors.black, 0.45)!], stops: const [0, 0.5, 1]).createShader(Rect.fromCircle(center: m, radius: r * 0.52)))
      ..drawCircle(m, r * 0.52, Paint()..style = PaintingStyle.stroke..strokeWidth = r * 0.035..color = const Color(0xFFFFE9A8));
  }

  @override
  bool shouldRepaint(_Marke alt) => alt.da != da || alt.signal != signal;
}

/// Alle Abzeichen auf einen Blick (Route `/geschichte/abzeichen`).
class AbzeichenSeite extends StatefulWidget {
  const AbzeichenSeite({super.key, this.zurueck = Routes.geschichte});

  /// Wohin „Zurück“ führt: in die Geschichte oder ins Profil.
  final String zurueck;

  @override
  State<AbzeichenSeite> createState() => _AbzeichenSeiteState();
}

class _AbzeichenSeiteState extends State<AbzeichenSeite> {
  late final _laden = () async {
    return (
      titel: (await Geschichte.laden()).titel,
      kapitel: (await Ermittlungen.verzeichnis()).kapitel,
      folgen: [for (final f in await Radiofolge.laden()) f.gehoert],
      post: [for (final z in await Zustellung.laden()) z.zugestellt],
    );
  }();

  /// Dorthin, wo es dieses Abzeichen gibt. Wer dort wieder geht, landet wieder hier.
  void _hin(Abzeichen a) {
    if (a.ziel != widget.zurueck) Rueckweg.merke(a.ziel, heim: widget.zurueck == Routes.geschichte ? Routes.geschichteAbzeichen : Routes.geschichteAbzeichenAusProfil);
    context.go(a.ziel);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final meta = context.watch<MetaStore>();
    return KapitelMusik(
      akte: null,
      szene: Kapitelszene.titel,
      child: FutureBuilder(
        future: _laden,
        builder: (context, snap) {
          final stand = snap.data == null ? null : abzeichenStand(meta, kapitel: snap.data!.kapitel, folgen: snap.data!.folgen, post: snap.data!.post);
          final da = stand?.values.where((s) => s.da >= s.von).length ?? 0;
          return Scaffold(
            backgroundColor: MFarben.von(context).grund,
            body: MKulisse(
              akte: '',
              offen: 0.5,
              child: MRahmen(
                marke: snap.data?.titel,
                titel: l.abzeichen_seite,
                untertitel: stand == null ? null : l.abzeichen_zahl(da, stand.length),
                aktionen: [MKnopf(text: l.common_back, art: MKnopfArt.zweit, icon: Icons.arrow_back_rounded, onPressed: () => context.go(widget.zurueck))],
                child: stand == null
                    ? Text(snap.hasError ? l.geschichte_fehler : l.abend_laedt, style: MSchrift.von(context).leise)
                    : LayoutBuilder(
                        builder: (context, box) {
                          final gross = MediaQuery.textScalerOf(context).scale(10) > 15;
                          final spalten = gross ? 1 : (box.maxWidth / 168).floor().clamp(2, 4);
                          final breite = (box.maxWidth - (spalten - 1) * 14) / spalten - 0.01;
                          final s = MSchrift.von(context);
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (fastGeschafft(stand) case final nah when nah.isNotEmpty) ...[
                                Semantics(header: true, child: Text(stand[nah.first]!.da == 0 ? l.abzeichen_anfang : l.abzeichen_nah, style: s.ueberschrift)),
                                const SizedBox(height: MMass.s12),
                                for (final a in nah) _Nah(a, stand[a]!, onTap: () => _hin(a)),
                                const SizedBox(height: MMass.s24),
                              ],
                              for (final g in Abzeichengruppe.values)
                                if ([for (final e in stand.entries) if (e.key.gruppe == g) e] case final alle) ...[
                                  if (g.index > 0) const SizedBox(height: MMass.s32),
                                  Semantics(
                                    header: true,
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: [
                                        Expanded(child: Text(g.titel(l), style: s.ueberschrift)),
                                        const SizedBox(width: MMass.s12),
                                        Text('${alle.where((e) => e.value.da >= e.value.von).length} / ${alle.length}', style: s.leise),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: MMass.s16),
                                  // Verliehene zuerst, damit jede Reihe mit dem Messing anfängt.
                                  Wrap(
                                    spacing: 14,
                                    runSpacing: MMass.s24,
                                    children: [
                                      for (final da in const [true, false])
                                        for (final e in alle)
                                          if ((e.value.da >= e.value.von) == da) SizedBox(width: breite, child: _Eintrag(e.key, e.value, onTap: () => _hin(e.key))),
                                    ],
                                  ),
                                ],
                            ],
                          );
                        },
                      ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Eintrag extends StatelessWidget {
  const _Eintrag(this.abzeichen, this.stand, {required this.onTap});

  final Abzeichen abzeichen;
  final ({int da, int von}) stand;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final f = MFarben.von(context), s = MSchrift.von(context);
    final da = stand.da >= stand.von;
    return Semantics(
      label: '${abzeichen.titel(l)}. ${abzeichen.text(l)} ${da ? l.abzeichen_verliehen : (stand.von > 1 ? '${stand.da} / ${stand.von}' : l.abzeichen_offen)}',
      button: true,
      onTap: onTap,
      excludeSemantics: true,
      child: MTipp(
        onTap: onTap,
        child: Column(
          children: [
            Dienstmarke(abzeichen, da: da, groesse: 108),
            const SizedBox(height: MMass.s8),
            Text(abzeichen.titel(l), textAlign: TextAlign.center, style: s.ueberschrift.copyWith(fontSize: 20, height: 1.1, color: da ? f.akzentHell : f.papier)),
            const SizedBox(height: 4),
            Text(abzeichen.text(l), textAlign: TextAlign.center, style: s.leise.copyWith(fontSize: 15, height: 1.3)),
            if (!da && stand.von > 1) ...[
              const SizedBox(height: MMass.s8),
              SizedBox(
                width: 112,
                height: 5,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: f.papier.withValues(alpha: 0.16)),
                  child: FractionallySizedBox(alignment: Alignment.centerLeft, widthFactor: stand.da / stand.von, child: ColoredBox(color: f.signal)),
                ),
              ),
              const SizedBox(height: 3),
              Text('${stand.da} / ${stand.von}', style: s.leise.copyWith(fontSize: 14)),
            ],
          ],
        ),
      ),
    );
  }
}

/// Eins, dem nicht mehr viel fehlt: quer, mit dem Weg dorthin.
class _Nah extends StatelessWidget {
  const _Nah(this.abzeichen, this.stand, {required this.onTap});

  final Abzeichen abzeichen;
  final ({int da, int von}) stand;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), s = MSchrift.von(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: MMass.s12),
      child: Semantics(
        button: true,
        label: '${abzeichen.titel(l)}. ${abzeichen.text(l)} ${stand.da} / ${stand.von}',
        excludeSemantics: true,
        onTap: onTap,
        child: MTipp(
          onTap: onTap,
          child: MTafel(
            padding: const EdgeInsets.fromLTRB(12, 10, 14, 10),
            child: Row(
              children: [
                Dienstmarke(abzeichen, da: false, groesse: 62),
                const SizedBox(width: MMass.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(abzeichen.titel(l), style: s.ueberschrift.copyWith(fontSize: 20, height: 1.1)),
                      const SizedBox(height: 2),
                      Text(abzeichen.text(l), style: s.leise.copyWith(fontSize: 15, height: 1.25)),
                      const SizedBox(height: 7),
                      Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: 5,
                              child: DecoratedBox(
                                decoration: BoxDecoration(color: f.papier.withValues(alpha: 0.16)),
                                child: FractionallySizedBox(alignment: Alignment.centerLeft, widthFactor: stand.da / stand.von, child: ColoredBox(color: f.signal)),
                              ),
                            ),
                          ),
                          const SizedBox(width: MMass.s12),
                          Text('${stand.da} / ${stand.von}', style: s.leise.copyWith(fontSize: 14)),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: MMass.s12),
                Icon(Icons.arrow_forward_rounded, size: 24, color: f.akzentHell),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
