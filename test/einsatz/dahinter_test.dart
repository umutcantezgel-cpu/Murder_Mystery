// Im Browser dauert ein Haus einige Sekunden. Es entsteht darum schon, während der Auftrag davor liegt.
import 'package:flame/game.dart' show GameWidget;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/einsatz/einsatz_seite.dart';
import 'package:mordakte/game/mordakte_game.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/stil/schonung.dart';
import 'package:mordakte/stil/thema.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../party_widgets/hilfe.dart';

void main() {
  testWidgets('Im Browser entsteht das Haus schon hinter dem Auftrag', (t) async {
    Schonung.an = true;
    addTearDown(() => Schonung.an = false);
    t.view.physicalSize = const Size(1280, 720);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    SharedPreferences.setMockInitialValues({});
    final m = (await t.runAsync(MetaStore.load))!;
    Future<void> laufe(double s) async {
      for (var i = 0; i < s * 30; i++) {
        await t.pump(const Duration(milliseconds: 33));
      }
    }

    await t.pumpWidget(
      ChangeNotifierProvider.value(
        value: m,
        child: MaterialApp(locale: const Locale('de'), localizationsDelegates: L.localizationsDelegates, supportedLocales: L.supportedLocales, theme: buildMordakteTheme(), home: const EinsatzSeite(id: 'ravensmoor_1')),
      ),
    );
    for (var i = 0; i < 60 && find.text('Hineinschleichen').evaluate().isEmpty; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await t.pump(const Duration(milliseconds: 50));
    }
    final spiel = find.byType(EinsatzSpiel, skipOffstage: false);
    final vorher = t.state<EinsatzSpielState>(spiel);
    await laufe(1);
    expect((vorher.karte.steht, vorher.karte.sekunden), (true, 0), reason: 'Beim Lesen läuft keine Zeit');
    await bisDerOrtSteht(t, () => t.widget<GameWidget<MordakteGame>>(find.byType(GameWidget<MordakteGame>)).game!);
    await t.tap(find.text('Hineinschleichen'));
    await laufe(0.5);
    expect(t.state<EinsatzSpielState>(spiel), same(vorher), reason: 'dasselbe Haus, nicht neu gebaut');
    expect((vorher.karte.steht, vorher.karte.sekunden > 0), (false, true));
    await t.sendKeyEvent(LogicalKeyboardKey.keyC);
    await laufe(0.2);
    expect(vorher.karte.geduckt, isTrue, reason: 'Die Tasten gehören dem Haus');
    await t.pumpWidget(const SizedBox());
  });
}
