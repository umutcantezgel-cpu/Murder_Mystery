import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/abend/abend_speicher.dart';
import 'package:mordakte/abend/online/beitreten_seite.dart';
import 'package:mordakte/app/app.dart';
import 'package:mordakte/app/app_state.dart';
import 'package:mordakte/detektei/akten.dart';
import 'package:mordakte/detektei/detektei_seite.dart';
import 'package:mordakte/geraet/in_der_app.dart';
import 'package:mordakte/geraet/schnellstart.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/party/sitzung.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('Adressen von außen öffnen nur freigegebene Seiten', () {
    String? ziel(String a) => AppAdresse.ziel(Uri.parse(a));
    expect(ziel('mordakte://app/beitreten?raum=ABC-DEF'), '/beitreten?raum=ABC-DEF');
    expect(ziel('mordakte://app/weiter'), '/weiter');
    expect(ziel('https://example.org/#/beitreten?raum=ABC-DEF'), '/beitreten?raum=ABC-DEF');
    for (final fremd in ['mordakte://app/party?party=x', 'mordakte://app', 'mordakte://app/../ebenen', 'https://example.org/']) {
      expect(ziel(fremd), '/', reason: fremd);
    }
    expect(ziel('/beitreten?raum=ABC-DEF'), isNull, reason: 'von innen bleibt alles, wie es ist');
    expect(InDerAppOeffnen.adresse('/beitreten?raum=ABC-DEF', android: true), contains('package=de.codayweb.mordakte'));
  });

  testWidgets('Einladung und App-Symbol führen in die laufende App', (t) async {
    Schnellstart.instanz.vergessen();
    final menues = <List<Object?>>[];
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(Schnellstart.kanal, (ruf) async {
      if (ruf.method == 'spruenge') menues.add(ruf.arguments as List<Object?>);
      return null;
    });
    addTearDown(() => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(Schnellstart.kanal, null));
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    SharedPreferences.setMockInitialValues({});
    AbendSpeicher.abgelegt.value = null;
    final app = AppState(meta: MetaStore.memory()..name = 'Test', scenarios: const {});
    await t.runAsync(() async {
      await AktenKatalog.laden();
      await t.pumpWidget(MordakteApp(app: app));
    });
    Future<void> warten() async {
      for (var i = 0; i < 20; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
        await t.pump(const Duration(milliseconds: 50));
      }
    }

    await warten();
    expect(find.byType(DetekteiSeite), findsOneWidget);
    expect([for (final e in menues.last) (e! as Map)['id']], ['geschichte', 'mitspielen', 'tag', 'abend']);
    final ablage = await SharedPreferences.getInstance();
    await ablage.setString(AbendSpeicher.schluessel, jsonEncode({'format': PartySitzung.abendstandFormate.first, 'titel': 'Ravensmoor'}));
    AbendSpeicher.abgelegt.value = true;
    await warten();
    expect(menues.last.first, containsPair('adresse', 'mordakte://app/weiter'));
    expect(menues.last.first, containsPair('dazu', 'Ravensmoor'));

    // So reicht Flutter eine Adresse vom System weiter, wenn die App schon läuft.
    await t.binding.handlePushRoute('mordakte://app/beitreten?raum=abcdef');
    await warten();
    expect(find.byType(BeitretenSeite), findsOneWidget);
    final code = t.widget<TextField>(find.byKey(const ValueKey('beitreten-code')));
    expect(code.controller!.text, 'ABC-DEF', reason: 'Der Raumcode steht schon da');

    // „Weiterspielen“, obwohl nichts mehr bereitliegt: zurück zum Start.
    await t.binding.handlePushRoute('mordakte://app/weiter');
    await warten();
    expect(find.byType(DetekteiSeite), findsOneWidget);
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox.shrink());
    app.dispose();
  }, variant: const TargetPlatformVariant({TargetPlatform.android, TargetPlatform.iOS}));
}
