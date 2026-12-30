// Wer nur Tasten hat, muss erfahren, wie man damit greift und zieht: Sonst schüttelt niemand die Glocke.
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/stil/stil.dart';

import 'probe.dart';
import 'szenen.dart';

Finder _taste(String t) => find.widgetWithText(MTaste, t);

void main() {
  testWidgets('Lenken die Tasten, steht dabei, wie man greift und zieht; mit der Maus geht es wieder', (t) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    await zeigeHandgriff(t, laermstreifenSzene, groesse: const Size(1280, 720));
    expect(find.byType(MTaste), findsNothing);
    // Schon das erste E: Man sieht, worauf es drückt und wie es weitergeht.
    await t.sendKeyEvent(LogicalKeyboardKey.keyE);
    await warte(t);
    expect(_taste('Pfeile'), findsNWidgets(2));
    expect(_taste('E'), findsNWidgets(2));
    expect(_taste('T'), findsOneWidget);
    final maus = await t.createGesture(kind: PointerDeviceKind.mouse);
    await maus.addPointer(location: const Offset(600, 300));
    await maus.moveTo(const Offset(640, 320));
    await warte(t);
    expect(find.byType(MTaste), findsNothing);
    await maus.removePointer();
    await t.pumpWidget(const SizedBox());
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('Führen die Pfeile keinen Zeiger, steht nur der Tipp da; am Handy nichts', (t) async {
    await zeigeHandgriff(t, laermstreifenSzene);
    await t.sendKeyEvent(LogicalKeyboardKey.keyE);
    await warte(t);
    expect(find.byType(MTaste), findsNothing);
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    await zeigeHandgriff(t, sterneSzene, groesse: const Size(1280, 720));
    await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await warte(t);
    expect(_taste('Pfeile'), findsNothing);
    expect(_taste('T'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    debugDefaultTargetPlatformOverride = null;
  });
}
