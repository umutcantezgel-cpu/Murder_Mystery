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

  testWidgets('Ohne Fadenkreuz steht da, was die Pfeile und E in dieser Aufgabe tun; am Handy nichts', (t) async {
    await zeigeHandgriff(t, laermstreifenSzene);
    await t.sendKeyEvent(LogicalKeyboardKey.keyE);
    await warte(t);
    expect(find.byType(MTaste), findsNothing);
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    // Die Sterne: bewegen und drücken, zu ziehen gibt es nichts.
    await zeigeHandgriff(t, sterneSzene, groesse: const Size(1280, 720));
    await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await warte(t);
    expect(_taste('Pfeile'), findsOneWidget);
    expect(_taste('E'), findsOneWidget);
    // Beim Fernrohr tut E nichts, dafür stellen die Bildtasten scharf.
    await zeigeHandgriff(t, const {'titel': 'Fernrohr', 'handgriff': 'fernrohr', 'ziele': [{'id': 'vier', 'ort': 'zehner', 'name': 'Der Vierte', 'text': 'Er sitzt noch oben.'}]}, groesse: const Size(1280, 720));
    await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await warte(t);
    expect(_taste('Bild auf, ab'), findsOneWidget);
    expect(_taste('E'), findsNothing);
    await t.pumpWidget(const SizedBox());
    debugDefaultTargetPlatformOverride = null;
  });
}
