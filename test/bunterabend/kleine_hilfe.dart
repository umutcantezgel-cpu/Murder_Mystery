import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/bunterabend/nummern/fehlt.dart';
import 'package:mordakte/bunterabend/zwischen.dart';

/// Ein Schnitt von oben nach unten durch die Mitte des Tellers.
Future<void> teileTorte(WidgetTester t, {double schief = 0}) async {
  final r = t.getRect(find.byKey(const ValueKey('teilen-torte')));
  await t.dragFrom(r.center.translate(-schief, -r.height * 0.46), Offset(2 * schief, r.height * 0.92));
  await t.pump();
  for (var i = 0; i < 12; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

/// Merkt sich alles und tippt sofort auf das, was fehlt. [daneben] greift beim ersten Mal erst einmal falsch.
Future<void> findeWasFehlt(WidgetTester t, {bool daneben = false}) async {
  await t.ensureVisible(find.byKey(const ValueKey('fehlt-los')));
  await t.tap(find.byKey(const ValueKey('fehlt-los')));
  await t.pump();
  final s = t.state<RequisitenspielState>(find.byType(Requisitenspiel));
  var getippt = 0;
  for (var i = 0; i < 1000 && getippt < Requisitentisch.runden; i++) {
    await t.pump(const Duration(milliseconds: 100));
    final weg = s.fehlt;
    if (weg == null) continue;
    if (daneben && getippt == 0) {
      final falsch = s.widget.tisch.auftritte[0].wahl.firstWhere((x) => x != weg);
      await t.tap(find.byKey(ValueKey('fehlt-wahl-$falsch')));
      await t.pump();
    }
    await t.tap(find.byKey(ValueKey('fehlt-wahl-$weg')));
    await t.pump();
    getippt++;
  }
  expect(getippt, Requisitentisch.runden);
  for (var i = 0; i < 16; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}
