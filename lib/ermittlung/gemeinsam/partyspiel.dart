import 'package:flutter/material.dart';

import '../../app/router.dart';
import '../../l10n/lookup.dart';
import 'runde.dart';

/// Was die Runde außer Kapiteln und Verhandlungen spielen kann, alle mit dem eigenen Gerät.
enum Partyspiel {
  puppenhaus(RundenKapitel.puppenhaus, Icons.other_houses_rounded, 'ins-puppenhaus', Routes.puppenhaus, Routes.puppenrunde),
  bunterabend(RundenKapitel.bunterabend, Icons.theater_comedy_rounded, 'an-die-buehne', Routes.detektei, Routes.bunterabend),
  rueckwaerts(RundenKapitel.rueckwaerts, Icons.nights_stay_rounded, 'ins-fremde-haus', Routes.rueckwaerts, Routes.rueckwaertsrunde),
  butler(RundenKapitel.butler, Icons.notifications_active_rounded, 'an-die-glocken', Routes.butler, Routes.butlerrunde),
  gesucht(RundenKapitel.gesucht, Icons.person_search_rounded, 'an-die-wand', Routes.gesucht, Routes.gesuchtrunde),
  hotel(RundenKapitel.hotel, Icons.room_service_rounded, 'an-die-rezeption', Routes.hotel, Routes.hotelrunde),
  alibi(RundenKapitel.alibi, Icons.style_rounded, 'an-den-tisch', Routes.alibi, Routes.alibirunde),
  augenzeuge(RundenKapitel.augenzeuge, Icons.train_rounded, 'an-den-zug', Routes.augenzeuge, Routes.zeugenrunde),
  geruecht(RundenKapitel.geruecht, Icons.campaign_rounded, 'in-die-kueche', Routes.geruecht, Routes.geruechtrunde),
  maulwurf(RundenKapitel.maulwurf, Icons.flashlight_on_rounded, 'ins-buero', Routes.maulwurf, Routes.maulwurfrunde),
  vogelfrei(RundenKapitel.vogelfrei, Icons.diamond_rounded, 'ans-brett', Routes.vogelfrei, Routes.vogelfreirunde),
  kabinett(RundenKapitel.kabinett, Icons.timer_rounded, 'an-den-schrank', Routes.kabinett, Routes.wettrunde),
  fuchsjagd(RundenKapitel.fuchsjagd, Icons.cell_tower_rounded, 'ins-revier', Routes.fuchsjagd, Routes.jagdrunde),
  unruh(RundenKapitel.unruh, Icons.key_rounded, 'ins-haus', Routes.unruh, Routes.unruhRunde);

  const Partyspiel(this.id, this.zeichen, this.knopf, this.woher, this.weg);

  /// Kennung in [RundenKapitel].
  final String id;
  final IconData zeichen;

  /// Schlüssel des Knopfs, der es aufschlägt.
  final String knopf;

  /// Die Seite, von der man zum Treffpunkt kommt, und die, auf der gespielt wird.
  final String woher, weg;

  /// Farben und Raum hinter dem Treffpunkt, siehe `AkteStil`, und das Plakatmotiv, freigestellt.
  String get akte => this == fuchsjagd ? 'peilwagen' : id;
  String get motiv => 'assets/plakate/$id.webp';

  /// Kann der große Bildschirm es zeigen (`lib/grosse_buehne/`)? Die anderen spielt man ganz auf den Handys.
  bool get aufBuehne => switch (this) { bunterabend || butler || gesucht || hotel || alibi || augenzeuge || geruecht || maulwurf || vogelfrei || kabinett || unruh => true, _ => false };

  /// Ab so vielen Leuten macht es Spaß.
  int get ab => switch (this) { maulwurf => 5, alibi => 3, _ => 2 };

  static Partyspiel? von(String? id) => values.where((s) => s.id == id).firstOrNull;

  String titel(L l) => switch (this) { puppenhaus => l.phaus_runde_titel, bunterabend => l.bunt_titel, rueckwaerts => l.ein_titel, butler => l.but_titel, gesucht => l.gesucht_titel, hotel => l.hotel_titel, alibi => l.alibi_titel, augenzeuge => l.zeuge_titel, geruecht => l.geruecht_titel, maulwurf => l.maul_titel, vogelfrei => l.vog_titel, kabinett => l.wette_titel, unruh => l.unruh_titel, fuchsjagd => l.jagd_titel };
  String unter(L l) => switch (this) { puppenhaus => l.phaus_runde_text, bunterabend => l.bunt_unter, rueckwaerts => l.ein_unter, butler => l.emp_unter, gesucht => l.fahnd_unter, hotel => l.spaet_unter, alibi => l.alibi_unter_jeder, augenzeuge => l.zeuge_unter_jeder, geruecht => l.geruecht_unter, maulwurf => l.maul_unter, vogelfrei => l.vog_unter, kabinett => l.wette_unter, unruh => l.unruh_unter_jeder, fuchsjagd => l.jagd_unter };
  String hin(L l) => switch (this) { puppenhaus => l.phaus_runde_los, bunterabend => l.bunt_hin, rueckwaerts => l.ein_hin, butler => l.emp_hin, gesucht => l.fahnd_hin, hotel => l.spaet_hin, alibi => l.alibi_spielen, augenzeuge => l.zeuge_hin, geruecht => l.geruecht_hin, maulwurf => l.maul_hin, vogelfrei => l.vog_hin, kabinett => l.wette_hin, unruh => l.unruh_hin, fuchsjagd => l.jagd_los };

  /// Worum es geht, für alle, die gleich mit diesem Ziel zum Treffpunkt kommen.
  String? text(L l) => switch (this) { puppenhaus => null, bunterabend => l.bunt_text, rueckwaerts => l.ein_text, butler => l.emp_text, gesucht => l.fahnd_text, hotel => l.spaet_text, alibi => l.alibi_jeder_text, augenzeuge => l.zeuge_jeder_text, geruecht => l.geruecht_text, maulwurf => l.maul_1, vogelfrei => l.vog_1, kabinett => l.wette_text, unruh => l.unruh_jeder_text, fuchsjagd => l.jagd_runde_text };

  /// Wo man dasselbe mit einem einzigen Gerät für alle spielt.
  String? get einGeraet => switch (this) { bunterabend => Routes.bunterabendReihum, butler => Routes.butler, gesucht => Routes.gesucht, hotel => Routes.hotelRunde, alibi => Routes.alibi, augenzeuge => Routes.augenzeuge, geruecht => Routes.geruecht, maulwurf => Routes.maulwurf, vogelfrei => Routes.vogelfrei, _ => null };
}
