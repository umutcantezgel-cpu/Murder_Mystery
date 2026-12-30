import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte/app/app.dart';
import 'package:mordakte/app/app_state.dart';
import 'package:mordakte/app/router.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Die Zurück-Geste von Android: Von jeder Seite aus führt sie Schritt für Schritt zur Startseite, erst dort verlässt
/// sie die App. Android fragt vorher nach (`setFrameworkHandlesBack`), ob die App die Geste selbst braucht.
void main() {
  const wege = [
    Routes.kasse, Routes.heute, '${Routes.zeitung}?aus=heute', '${Routes.augenzeuge}?tag=heute&aus=heute', Routes.zeitung, '${Routes.zeitung}?raetsel=kreuzwort', '${Routes.zeitung}?raetsel=bild', '${Routes.zeitung}?raetsel=krimi', '${Routes.zeitung}?raetsel=sammelband', '${Routes.zeitung}?raetsel=roman', '${Routes.zeitung}?aus=buero', //
    Routes.kabinett, '${Routes.kabinett}?tag=heute', '${Routes.kabinett}?turnier=1', '${Routes.kabinett}?fach=lampen', '${Routes.kabinett}?tag=heute&aus=zeitung', //
    Routes.puppenhaus, '${Routes.puppenhaus}?tag=heute&aus=zeitung', '${Routes.puppenhaus}?los=1', Routes.puppenrunde, //
    Routes.alibi, '${Routes.alibi}?aus=gemeinsam', Routes.bunterabend, Routes.bunterabendTreffen, Routes.bunterabendReihum, Routes.generalprobe, '${Routes.generalprobe}?tag=heute&aus=heute', Routes.rueckwaerts, '${Routes.rueckwaerts}?tag=heute&aus=heute', Routes.rueckwaertsTreffen, Routes.grosseBuehne, Routes.geruecht, Routes.geruechtTreffen, Routes.gesuchtTreffen, Routes.hotelTreffen, Routes.butlerTreffen, Routes.gesucht, Routes.butler, '${Routes.butler}?tag=heute', '${Routes.butler}?duell=1', Routes.maulwurf, Routes.maulwurfTreffen, Routes.stammrunde, '${Routes.stammrunde}?spiel=gesucht', Routes.passagiere, '${Routes.passagiere}?tag=heute&aus=zeitung', Routes.elstern, '${Routes.elstern}?tag=heute&aus=zeitung', Routes.vogelfrei, '${Routes.vogelfrei}?tag=heute&aus=zeitung', Routes.vogelfreiTreffen, Routes.hotel, Routes.hotelRunde, //
    Routes.augenzeuge, '${Routes.augenzeuge}?tag=heute', '${Routes.augenzeuge}?aus=gemeinsam', '${Routes.augenzeuge}?tag=heute&aus=zeitung', //
    Routes.unruh, '${Routes.unruh}?tag=heute&aus=zeitung', '${Routes.unruh}?aus=gemeinsam', Routes.unruhBuch, '${Routes.unruhBuch}?auflage=87&papagei=en', Routes.unruhTreffen, //
    Routes.ohrenzeuge, '${Routes.ohrenzeuge}?los=1', '${Routes.ohrenzeuge}?tag=heute&aus=zeitung', '${Routes.peilwagen}?tag=heute&aus=zeitung', '${Routes.aufSendung}?tag=heute&aus=zeitung', //
    Routes.aufSendung, '${Routes.aufSendung}?los=1', Routes.stummfilm, '${Routes.stummfilm}?los=1', //
    Routes.buero, Routes.tagesfall, '${Routes.tagesfall}?aus=zeitung', Routes.einsaetze, Routes.beschattungen, //
    Routes.geschichte, Routes.geschichteAbzeichen, Routes.geschichteAbzeichenAusProfil, Routes.geschichteKartei, Routes.geschichteAsservate, Routes.geschichteRand, Routes.geschichteWege, //
    Routes.gemeinsam, Routes.abendNeu, Routes.beitreten, Routes.sammlung, Routes.sammlungDeck, Routes.profile, //
    '/akte/ravensmoor', '/akte/schlosskeller/druck', '/akte/ravensmoor/steckbriefe', '/akte/ravensmoor/ideen', '/akte/ravensmoor/einladung', '/ermittlung/ravensmoor/1', //
  ];

  for (final weg in wege) {
    testWidgets('Zurück von $weg', (t) async {
      bool? brauchtGeste;
      var verlassen = false;
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (ruf) async {
        if (ruf.method == 'SystemNavigator.setFrameworkHandlesBack') brauchtGeste = ruf.arguments as bool;
        if (ruf.method == 'SystemNavigator.pop') verlassen = true;
        return null;
      });
      addTearDown(() => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
      rootBundle.clear();
      SharedPreferences.setMockInitialValues({});
      t.view.physicalSize = const Size(390, 844);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      final app = AppState(meta: MetaStore.memory()..name = 'Test', scenarios: const {});
      await t.runAsync(() => t.pumpWidget(MordakteApp(app: app, initialLocation: weg)));
      Future<void> warten() async {
        for (var i = 0; i < 16; i++) {
          await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 6)));
          await t.pump(const Duration(milliseconds: 60));
        }
      }

      String wo() => GoRouter.of(t.element(find.byType(Navigator).last)).state.uri.toString();
      await warten();
      final pfad = [wo()];
      while (wo() != Routes.start && pfad.length < 7) {
        expect(brauchtGeste, isTrue, reason: 'Auf ${pfad.join(' > ')} würde Android die App schließen');
        await t.binding.handlePopRoute();
        await warten();
        expect(verlassen, isFalse, reason: pfad.join(' > '));
        pfad.add(wo());
      }
      debugPrint(pfad.join(' > '));
      expect(pfad.last, Routes.start, reason: pfad.join(' > '));
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 10));
    });
  }
}
