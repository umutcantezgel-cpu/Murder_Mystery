import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/detektei/name_dialog.dart';
import 'package:mordakte/ermittlung/gemeinsam/lobby.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../party_widgets/hilfe.dart';

void main() {
  setUpAll(echteSchriften);

  Future<void> oeffne(WidgetTester t, MetaStore meta) async {
    SharedPreferences.setMockInitialValues({});
    t.view.physicalSize = const Size(360, 640);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(ChangeNotifierProvider.value(
      value: meta,
      child: MaterialApp(theme: buildMordakteTheme(), locale: const Locale('de'), supportedLocales: L.supportedLocales, localizationsDelegates: L.localizationsDelegates, home: const GemeinsamSeite()),
    ));
    await t.pump(const Duration(milliseconds: 500));
  }

  int gewaehlt(WidgetTester t) => int.parse((t.widgetList<Gesichtskachel>(find.byType(Gesichtskachel)).singleWhere((k) => k.gewaehlt).key! as ValueKey<String>).value.split('-').last);

  testWidgets('Wer noch kein Gesicht hat, bekommt eines ausgelost und kann ein anderes nehmen', (t) async {
    await oeffne(t, MetaStore.memory()..name = 'Ben');
    final anderes = gewaehlt(t) == 7 ? 6 : gewaehlt(t) + 1;
    await t.ensureVisible(find.byKey(ValueKey('gesicht-$anderes')));
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(find.byKey(ValueKey('gesicht-$anderes')));
    await t.pump();
    expect(gewaehlt(t), anderes);
    expect(t.takeException(), isNull);
  });

  testWidgets('Wer schon ein eigenes hat, wird nicht gefragt', (t) async {
    final meta = MetaStore.memory()..name = 'Ben';
    await oeffne(t, meta..loadout = meta.loadout.mit(gesicht: ErsterAusweis.gesichter[3]));
    expect(find.byType(Gesichtskachel), findsNothing);
  });
}
