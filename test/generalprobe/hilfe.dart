import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/bunterabend/nummer.dart';
import 'package:mordakte/bunterabend/nummern/butler.dart';
import 'package:mordakte/bunterabend/nummern/tat.dart';
import 'package:mordakte/bunterabend/zwischen.dart';

import '../bunterabend/kleine_hilfe.dart';
import '../butler/koenner.dart' as koenner;

Future<void> tippe(WidgetTester t, String key) async {
  final wo = find.byKey(ValueKey(key));
  for (var i = 0; i < 60 && wo.evaluate().isEmpty; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
  expect(wo, findsOneWidget, reason: key);
  if (Scrollable.maybeOf(t.element(wo)) != null) await Scrollable.ensureVisible(t.element(wo), alignment: 0.5);
  await t.pump(const Duration(milliseconds: 60));
  await t.tap(wo);
  await t.pump(const Duration(milliseconds: 60));
  expect(t.takeException(), isNull, reason: key);
}

/// Der Vorhang ist eben aufgegangen: Diese Nummer spielt jemand, der sie kann. [schlecht] gibt sich keine Mühe.
Future<void> spieleNummer(WidgetTester t, Nummernart art, int saat, {bool schlecht = false}) async {
  for (var i = 0; i < 18; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
  switch (art) {
    case Nummernart.glas:
      await t.pump(const Duration(seconds: 8));
      await t.pump(const Duration(seconds: 1));
      await tippe(t, 'glas-gib');
    case Nummernart.zwoelf:
      await tippe(t, 'zwoelf-los');
      final ganz = (Umlauf(saat).sekunden * 1000).round();
      for (var ms = 0; ms < ganz - (schlecht ? 3000 : 0); ms += 50) {
        await t.pump(const Duration(milliseconds: 50));
      }
      await t.tap(find.byKey(const ValueKey('zwoelf-jetzt')));
    case Nummernart.butler:
      await koenner.dieneMit(t, t.state<ButlernummerState>(find.byType(Butlernummer)).werk!, patzt: (nr) => schlecht);
    case Nummernart.teilen:
      await teileTorte(t, schief: schlecht ? 60 : 4);
    case Nummernart.fehlt:
      await findeWasFehlt(t, daneben: schlecht);
    case Nummernart.monokel:
      await maleMonokel(t, ei: schlecht ? 0.3 : 0.02);
    case Nummernart.applaus:
      await klatscheNach(t, daneben: schlecht ? 300 : 0);
    case _:
      await tippe(t, 'tat-los');
      final haus = t.state<TatorthausState>(find.byType(Tatorthaus));
      for (var i = 0; i < 4000 && haus.mounted && !haus.widget.fertig; i++) {
        await t.pump(const Duration(milliseconds: 40));
        if (!haus.mounted) break;
        if (haus.siehtDieb case final f? when !schlecht || i % 50 == 0) await t.tap(find.byKey(ValueKey('tat-fenster-$f')));
      }
  }
  await t.pump();
}
