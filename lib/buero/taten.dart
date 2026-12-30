import 'package:flutter/material.dart';

import '../app/router.dart';
import '../ermittlung/zitat.dart';
import '../geschichte/geschichte.dart';
import '../geschichte/nachtradio.dart';
import '../geschichte/zustellung.dart';
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../tagesfall/tagesfall.dart';
import 'moebel.dart';

/// Was auf dem Knopf steht, wenn man vor einem Möbel steht.
String tatwort(L l, Moebel m, {bool brennt = true}) => switch (m.tut) {
  null when m.leuchtet => brennt ? l.ermittlung_ding_licht_aus : l.ermittlung_ding_licht_an,
  null when m.gruppe == Moebelgruppe.klang => l.buero_spielen,
  null => l.buero_ansehen,
  'licht' => brennt ? l.ermittlung_ding_licht_aus : l.ermittlung_ding_licht_an,
  'sitzen' => l.buero_hinsetzen,
  'tagesfall' => l.buero_abheben,
  'radio' => l.buero_lauschen,
  'platten' => l.buero_auflegen,
  'hinaus' => l.buero_hinausgehen,
  'phantom' => l.buero_zeichnen,
  'sterne' => l.buero_hindurchsehen,
  'geschichte' || 'asservate' || 'profil' || 'post' || 'puppenhaus' || 'ablage' => l.buero_oeffnen,
  _ => l.buero_blaettern,
};

/// Ein Weg aus dem Büro hinaus: in eine Spielart, eine Liste, einen Fall.
typedef Ausgang = ({String text, IconData icon, String ziel});

/// Was die Detektei von den Fällen weiß; einmal geladen.
class Aktenlage {
  const Aktenlage(this.geschichte, this.radio, this.post);
  final Geschichte geschichte;
  final List<Radiofolge> radio;
  final List<Zustellung> post;

  static Future<Aktenlage> laden() async {
    final (g, r, p) = await (Geschichte.laden(), Radiofolge.laden(), Zustellung.laden()).wait;
    return Aktenlage(g, r, p);
  }

  bool _teilFertig(MetaStore m, String teil) => geschichte.teile.any((t) => t.id == teil && t.fertig(m));

  Radiofolge? neueFolge(MetaStore m) => radio.where((r) => m.ermittlungFertig(r.ab) != null && !m.geschichteGetan(r.gehoert)).firstOrNull;
  Radiofolge? letzteFolge(MetaStore m) => radio.where((r) => m.ermittlungFertig(r.ab) != null).lastOrNull;
  Zustellung? offenePost(MetaStore m) => post.where((z) => !m.geschichteGetan(z.zugestellt) && _teilFertig(m, z.nach)).firstOrNull;

  /// Woran etwas wartet, nach [Moebel.tut].
  Set<String> offen(MetaStore m) => {
    if (m.tagesfall(Tagesfall.kennung(Tagesfall.heute)) == null) 'tagesfall',
    if (neueFolge(m) != null) 'radio',
    if (offenePost(m) != null) 'post',
  };

  String? titel(String kapitel) => geschichte.kapitel.where((k) => k.id == kapitel).firstOrNull?.titel;

  /// Wohin ein Möbel führt. Leer: Man sieht es sich nur an.
  List<Ausgang> wege(L l, MetaStore m, String? tut) => switch (tut) {
    'tagesfall' => [(text: l.buero_zu_tagesfall, icon: Icons.call_rounded, ziel: Routes.tagesfall)],
    'geschichte' => [(text: l.buero_zu_geschichte, icon: Icons.menu_book_rounded, ziel: Routes.geschichte)],
    'weiter' => switch (geschichte.naechstes(m)) {
      null => const [],
      final k => [(text: l.buero_weiter_mit(zitat(l, k.titel)), icon: Icons.play_arrow_rounded, ziel: Routes.ermittlungVon(k.id))],
    },
    'radio' => switch (neueFolge(m) ?? letzteFolge(m)) {
      null => const [],
      final r => [(text: '${l.buero_zu_radio}: ${r.titel}', icon: Icons.radio_rounded, ziel: Routes.geschichteRadio(r.nr))],
    },
    'post' => switch (offenePost(m)) {
      null => const [],
      final z => [(text: z.titel, icon: Icons.markunread_mailbox_rounded, ziel: Routes.geschichtePost(z.id))],
    },
    'kartei' => [(text: l.buero_zu_kartei, icon: Icons.contact_page_rounded, ziel: Routes.geschichteKartei)],
    'asservate' => [(text: l.buero_zu_asservate, icon: Icons.inventory_2_rounded, ziel: Routes.geschichteAsservate)],
    'wege' => [(text: l.buero_zu_wege, icon: Icons.alt_route_rounded, ziel: Routes.geschichteWege)],
    'profil' => [(text: l.buero_zu_profil, icon: Icons.badge_rounded, ziel: Routes.profile)],
    'abzeichen' => [(text: l.buero_zu_abzeichen, icon: Icons.military_tech_rounded, ziel: Routes.geschichteAbzeichen)],
    'gemeinsam' => [(text: l.buero_zu_gemeinsam, icon: Icons.groups_rounded, ziel: Routes.gemeinsam), (text: l.stamm_titel, icon: Icons.emoji_events_rounded, ziel: Routes.stammrunde), (text: l.alibi_titel, icon: Icons.how_to_vote_rounded, ziel: Routes.alibi), (text: l.zeuge_titel, icon: Icons.train_rounded, ziel: Routes.augenzeuge), (text: l.unruh_titel, icon: Icons.door_sliding_rounded, ziel: Routes.unruh), (text: l.geruecht_titel, icon: Icons.campaign_rounded, ziel: Routes.geruecht), (text: l.maul_titel, icon: Icons.flashlight_on_rounded, ziel: Routes.maulwurf), (text: l.gesucht_titel, icon: Icons.push_pin_rounded, ziel: Routes.gesucht), (text: l.hotel_titel, icon: Icons.key_rounded, ziel: Routes.hotel), (text: l.pass_titel, icon: Icons.directions_boat_filled_rounded, ziel: Routes.passagiere), (text: l.els_titel, icon: Icons.diamond_rounded, ziel: Routes.elstern), (text: l.ein_titel, icon: Icons.nights_stay_rounded, ziel: Routes.rueckwaerts), (text: l.vog_titel, icon: Icons.map_rounded, ziel: Routes.vogelfrei), (text: l.but_titel, icon: Icons.notifications_active_rounded, ziel: Routes.butler), (text: l.hand_titel, icon: Icons.back_hand_rounded, ziel: Routes.handschuh)],
    'sammlung' => [(text: l.buero_zu_sammlung, icon: Icons.style_rounded, ziel: Routes.sammlung)],
    'puppenhaus' => [(text: l.buero_zu_puppenhaus, icon: Icons.cottage_rounded, ziel: Routes.puppenhaus)],
    'zeitung' => [(text: l.zeitung_lesen, icon: Icons.newspaper_rounded, ziel: '${Routes.zeitung}?aus=buero')],
    'kabinett' => [(text: l.buero_zu_kabinett, icon: Icons.extension_rounded, ziel: Routes.kabinett)],
    'hinaus' => [
      (text: l.buero_zu_altstadt, icon: Icons.location_city_rounded, ziel: Routes.altstadt),
      (text: l.buero_zu_beschattung, icon: Icons.photo_camera_rounded, ziel: Routes.beschattungen),
      (text: l.buero_zu_einsatz, icon: Icons.nightlight_round, ziel: Routes.einsaetze),
    ],
    _ when tut?.startsWith('akte:') ?? false => [(text: l.buero_zu_akte, icon: Icons.folder_open_rounded, ziel: Routes.geschichteTeil(tut!.substring(5)))],
    _ => const [],
  };
}
