// Der Sprachumschalter im Profil: Die ganze Oberfläche wechselt sofort, die Wahl überlebt den
// Neustart, und ein abgelegter Abend geht in der neuen Sprache an derselben Stelle weiter.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/app/app.dart';
import 'package:mordakte/app/app_state.dart';
import 'package:mordakte/app/router.dart';
import 'package:mordakte/app/sprachwahl.dart';
import 'package:mordakte/l10n/sprache.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/party/daten.dart';
import 'package:mordakte/party/sitzung.dart';
import 'package:mordakte_core/mordakte_core.dart' show PartyPhase;
import 'package:shared_preferences/shared_preferences.dart';

import '../party_widgets/hilfe.dart' show neueSitzung, spieleBis;

void main() {
  tearDown(() => sprache.value = 'de');

  // Vor den Widgettests: Deren Zone behielte die Ladevorgänge des Bündels.
  test('Ein deutscher Abendstand geht auf Englisch an derselben Stelle weiter', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final deutsch = neueSitzung(daten: await PartyDaten.laden(rootBundle, fall: 'ravensmoor'), rollen: 6, pfad: 'butler', salz: 'RE7EU');
    spieleBis(deutsch, PartyPhase.entscheidungen, runde: 2);
    final stand = jsonDecode(jsonEncode(deutsch.abendstand)) as Map<String, Object?>;
    sprache.value = 'en';
    final englisch = PartySitzung.fortsetzen(await PartyDaten.laden(rootBundle, fall: 'ravensmoor'), stand);
    expect(englisch.phase, deutsch.phase);
    expect(englisch.runde, deutsch.runde);
    expect(englisch.kanon.fall['untertitel'], isNot(deutsch.kanon.fall['untertitel']));
  });

  testWidgets('Umschalten wechselt die Oberfläche und wird gemerkt', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(MordakteApp(
      app: AppState(meta: MetaStore.memory()..name = 'Test', scenarios: const {}),
      initialLocation: Routes.profile,
    ));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Profil'), findsOneWidget);
    // Die Sprache steht im Profil unter dem Reiter „Einstellungen“.
    await tester.ensureVisible(find.text('Einstellungen').last);
    await tester.tap(find.text('Einstellungen').last);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.ensureVisible(find.text('English'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('English'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Language'), findsOneWidget);
    expect(find.text('Zurück'), findsNothing);
    expect((await SharedPreferences.getInstance()).getString('mordakte.sprache'), 'en');
  });

  testWidgets('Der Start nimmt die gemerkte Sprache, sonst die des Geräts', (tester) async {
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    Future<String> start(String? gemerkt, List<Locale> geraet) async {
      SharedPreferences.setMockInitialValues({'mordakte.sprache': ?gemerkt});
      tester.platformDispatcher.localesTestValue = geraet;
      await Sprachwahl.starten();
      return sprache.value;
    }

    const deutsch = [Locale('de', 'AT')];
    const franzoesisch = [Locale('fr', 'FR')];
    expect(await start('en', deutsch), 'en');
    expect(await start('de', franzoesisch), 'de');
    expect(await start(null, deutsch), 'de');
    expect(await start(null, franzoesisch), 'en');
    expect(await start(null, const [Locale('fr'), Locale('de')]), 'de');
    expect(await start('xx', deutsch), 'de');
  });
}
