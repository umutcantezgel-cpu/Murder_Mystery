import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/bunterabend/nummern/applaus.dart';
import 'package:mordakte/bunterabend/nummern/fehlt.dart';
import 'package:mordakte/bunterabend/applaus.dart';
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

/// Ein Kreis in einem Zug. [ei] zieht ihn in die Breite, [grad] sagt, wie weit er herumgeht.
Future<void> maleMonokel(WidgetTester t, {double ei = 0, double grad = 360, double gross = 0.3}) async {
  final r = t.getRect(find.byKey(const ValueKey('monokel-spiegel')));
  Offset wo(double w) => r.center + Offset(math.cos(w * math.pi / 180) * (1 + ei), math.sin(w * math.pi / 180) * (1 - ei)) * r.width * gross;
  final g = await t.startGesture(wo(0));
  for (var w = 6.0; w <= grad; w += 6) {
    await g.moveTo(wo(w));
  }
  await g.up();
  await t.pump();
  for (var i = 0; i < 13; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

/// Klatscht alle drei Runden nach, jeden Abstand um [daneben] Millisekunden zu lang. [vergisst] lässt in der letzten Runde den letzten Klatscher weg.
Future<void> klatscheNach(WidgetTester t, {int daneben = 0, bool vergisst = false}) async {
  const bild = Duration(milliseconds: 10);
  await t.ensureVisible(find.byKey(const ValueKey('applaus-los')));
  await t.tap(find.byKey(const ValueKey('applaus-los')));
  await t.pump();
  final s = t.state<ApplausspielState>(find.byType(Applausspiel));
  for (var r = 0; r < Klatschtakt.runden; r++) {
    for (var i = 0; i < 1500 && s.muster == null; i++) {
      await t.pump(bild);
    }
    final m = s.muster!, mal = vergisst && r == Klatschtakt.runden - 1 ? m.length - 1 : m.length;
    await t.tap(find.byKey(const ValueKey('applaus-flaeche')));
    for (var i = 0; i < mal; i++) {
      for (var ms = 0; ms < m[i] * s.widget.takt.achtel + daneben; ms += 10) {
        await t.pump(bild);
      }
      await t.tap(find.byKey(const ValueKey('applaus-flaeche')));
    }
    for (var i = 0; i < 1000 && s.muster != null; i++) {
      await t.pump(bild);
    }
  }
  for (var i = 0; i < 26; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}
