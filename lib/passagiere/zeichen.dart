import 'package:flutter/material.dart';

import 'aussage.dart';
import 'beruf.dart';
import 'reise.dart';
import 'tisch.dart';

// Die Bilder für alles, was es an Bord gibt.

IconData berufsbild(Beruf b) => switch (b) {
  Beruf.pianist => Icons.piano_rounded,
  Beruf.buchhalter => Icons.calculate_rounded,
  Beruf.gouvernante => Icons.school_rounded,
  Beruf.sterndeuter => Icons.auto_awesome_rounded,
  Beruf.zoellner => Icons.luggage_rounded,
  Beruf.lotse => Icons.explore_rounded,
  Beruf.schneider => Icons.checkroom_rounded,
  Beruf.taenzer => Icons.favorite_rounded,
  Beruf.fotograf => Icons.photo_camera_rounded,
  Beruf.feinschmecker => Icons.restaurant_rounded,
  Beruf.dolmetscher => Icons.translate_rounded,
  Beruf.detektiv => Icons.search_rounded,
  Beruf.anwalt => Icons.gavel_rounded,
  Beruf.landvermesser => Icons.straighten_rounded,
  Beruf.dichter => Icons.history_edu_rounded,
  Beruf.uhrmacher => Icons.watch_rounded,
  Beruf.schachmeister => Icons.grid_on_rounded,
  Beruf.standesbeamter => Icons.approval_rounded,
  Beruf.philosoph => Icons.psychology_rounded,
  Beruf.hellseher => Icons.visibility_rounded,
  Beruf.postbote => Icons.mail_rounded,
  Beruf.rechenkuenstler => Icons.functions_rounded,
  Beruf.oberin => Icons.church_rounded,
  Beruf.lehrer => Icons.menu_book_rounded,
};

IconData trickbild(Trick t) => switch (t) {
  Trick.schwindler => Icons.theater_comedy_rounded,
  Trick.nachahmer => Icons.content_copy_rounded,
  Trick.fluesterer => Icons.hearing_rounded,
  Trick.treuherz => Icons.favorite_border_rounded,
  Trick.zwilling => Icons.people_alt_rounded,
  Trick.baron => Icons.military_tech_rounded,
  Trick.diva => Icons.star_rounded,
};

IconData wetterbild(Wetter w) => switch (w) {
  Wetter.klar => Icons.nights_stay_rounded,
  Wetter.sturm => Icons.thunderstorm_rounded,
  Wetter.nebel => Icons.foggy,
  Wetter.dunkel => Icons.light_rounded,
  Wetter.masken => Icons.masks_rounded,
};

IconData hilfebild(Hilfe h) => switch (h) {
  Hilfe.tasche => Icons.front_hand_rounded,
  Hilfe.nachreden => Icons.hearing_rounded,
  Hilfe.gleich => Icons.balance_rounded,
  Hilfe.dreier => Icons.spa_rounded,
  Hilfe.ehrlicher => Icons.badge_rounded,
  Hilfe.verwirrt => Icons.healing_rounded,
  Hilfe.luegenzahl => Icons.calculate_rounded,
  Hilfe.schutz => Icons.shield_rounded,
  Hilfe.trinkgeld => Icons.savings_rounded,
  Hilfe.geduld => Icons.local_florist_rounded,
};

IconData stationsbild(Stationsart a) => switch (a) {
  Stationsart.kiosk => Icons.storefront_rounded,
  Stationsart.begegnung => Icons.forum_rounded,
  Stationsart.kombuese => Icons.soup_kitchen_rounded,
  Stationsart.insel => Icons.beach_access_rounded,
  Stationsart.kaffee => Icons.coffee_rounded,
  Stationsart.post => Icons.markunread_mailbox_rounded,
};

IconData merkmalbild(Merkmal m) => switch (m) {
  Merkmal.hut => Icons.checkroom_rounded,
  Merkmal.brille => Icons.visibility_rounded,
  Merkmal.bart => Icons.face_6_rounded,
  Merkmal.rot => Icons.palette_rounded,
  Merkmal.grau => Icons.elderly_rounded,
};

/// Der Satz als kleines Zeichen am Platz: ein Bild, eine Zahl oder beides.
({IconData? bild, String? text}) kurzform(Aussage a) => switch (a.art) {
  Satzart.zahl when a.plaetze.length == 1 => (bild: a.zahl == 0 ? Icons.check_rounded : Icons.close_rounded, text: null),
  Satzart.zahl => (bild: null, text: '${a.zahl}'),
  Satzart.mindestens => (bild: null, text: '${a.zahl}+'),
  Satzart.gerade => (bild: Icons.functions_rounded, text: null),
  Satzart.abstand => (bild: Icons.swap_horiz_rounded, text: '${a.zahl}'),
  Satzart.abstandRechts => (bild: Icons.redo_rounded, text: '${a.zahl}'),
  Satzart.richtung => (bild: a.zahl == 0 ? Icons.sync_alt_rounded : (a.zahl > 0 ? Icons.redo_rounded : Icons.undo_rounded), text: null),
  Satzart.vergleich => (bild: a.zahl == 0 ? Icons.drag_handle_rounded : (a.zahl > 0 ? Icons.arrow_back_rounded : Icons.arrow_forward_rounded), text: null),
  Satzart.paar => (bild: a.zahl == 1 ? Icons.link_rounded : Icons.link_off_rounded, text: null),
  Satzart.gleich => (bild: a.zahl == 1 ? Icons.drag_handle_rounded : Icons.call_split_rounded, text: null),
  Satzart.wenn => (bild: Icons.east_rounded, text: null),
  Satzart.falsche => (bild: Icons.record_voice_over_rounded, text: '${a.zahl}'),
  Satzart.stumm => (bild: Icons.more_horiz_rounded, text: null),
};
