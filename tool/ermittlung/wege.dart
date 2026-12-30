import 'package:mordakte/app/router.dart';

/// Alle Seiten, die die Prüfer abgehen: mit dem Kreuz (seiten_test.dart), blind (affe_test.dart) und ohne Netz
/// (ohne_netz_test.dart). Eine neue Seite kommt nur hier dazu.
const alleWege = [
  Routes.start, Routes.kasse, Routes.heute, '/titel', Routes.zeitung, '${Routes.zeitung}?raetsel=kreuzwort', '${Routes.zeitung}?raetsel=bild', //
  '${Routes.zeitung}?raetsel=krimi', Routes.kabinett, '${Routes.kabinett}?tag=heute', '${Routes.kabinett}?turnier=1', '${Routes.kabinett}?fach=lampen', //
  Routes.puppenhaus, '${Routes.puppenhaus}?los=1', Routes.puppenrunde, Routes.ohrenzeuge, '${Routes.ohrenzeuge}?los=1', Routes.peilwagen, //
  '${Routes.peilwagen}?los=1', Routes.fuchsjagd, '${Routes.fuchsjagd}?los=1', Routes.buero, Routes.tagesfall, Routes.einsaetze, Routes.beschattungen, //
  Routes.aufSendung, '${Routes.aufSendung}?los=1', Routes.altstadt, '${Routes.geschichteGericht}?akte=ravensmoor', Routes.profilErfolge, //
  Routes.geschichte, Routes.geschichteAbzeichen, Routes.geschichteKartei, Routes.geschichteAsservate, Routes.geschichteRand, Routes.geschichteWege, Routes.unruh, //
  '${Routes.unruh}?tag=heute', Routes.unruhBuch, '${Routes.unruhBuch}?auflage=87', Routes.alibi, Routes.augenzeuge, Routes.bunterabendReihum, //
  Routes.geruecht, Routes.geruechtTreffen, Routes.gesuchtTreffen, Routes.hotelTreffen, Routes.butlerTreffen, Routes.gemeinsam, Routes.abendNeu, Routes.beitreten, Routes.sammlung, Routes.sammlungDeck, Routes.profile, //
  '/akte/ravensmoor', '/akte/schlosskeller/druck', '/akte/ravensmoor/steckbriefe', '/akte/ravensmoor/ideen', '/akte/ravensmoor/einladung', //
  Routes.bunterabendTreffen, Routes.wettrundeTreffen, Routes.bunterabend, Routes.alibirundeTreffen, Routes.zeugenrundeTreffen, Routes.jagdrundeTreffen, //
  Routes.unruhTreffen, Routes.puppenrundeTreffen, Routes.stummfilm, '${Routes.stummfilm}?los=1', '${Routes.stummfilm}?zuzweit=1', Routes.gesucht, '${Routes.gesucht}?hut=1', Routes.rueckwaerts, '${Routes.rueckwaerts}?tag=heute', Routes.rueckwaertsTreffen, Routes.grosseBuehne, Routes.passagiere, '${Routes.passagiere}?tag=heute', Routes.elstern, '${Routes.elstern}?tag=heute', '${Routes.elstern}?los=4711-5', Routes.vogelfrei, '${Routes.vogelfrei}?tag=heute', Routes.vogelfreiTreffen, Routes.handschuh, '${Routes.handschuh}?club=1', Routes.butler, '${Routes.butler}?tag=heute', '${Routes.butler}?duell=1', Routes.hotel, Routes.hotelRunde, //
  '${Routes.gemeinsam}?ziel=bunterabend', Routes.maulwurf, Routes.maulwurfTreffen, Routes.stammrunde, Routes.generalprobe, '${Routes.generalprobe}?tag=heute', //
];
