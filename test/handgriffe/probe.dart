import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/party/daten.dart';
import 'package:mordakte/stil/thema.dart';

/// Stellt einen Handgriff bildschirmfüllend auf.
Future<void> zeigeHandgriff(WidgetTester t, Map<String, Object?> szene, {PartyDaten? daten, ValueChanged<HandgriffErgebnis>? onFertig, VoidCallback? onZurueck, VoidCallback? onAbgeben, Size groesse = const Size(390, 844), Object? stand, ValueChanged<Object>? onStand, double schrift = 1, bool ruhig = false, Key? schluessel}) async {
  t.view.physicalSize = groesse;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(
    theme: buildMordakteTheme(),
    locale: const Locale('de'),
    localizationsDelegates: L.localizationsDelegates,
    supportedLocales: L.supportedLocales,
    builder: (context, kind) => MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(schrift), disableAnimations: ruhig),
      child: kind!,
    ),
    home: Scaffold(body: HandgriffSzene(key: schluessel, szene: szene, daten: daten, stand: stand, onStand: onStand, onFertig: onFertig ?? (_) {}, onZurueck: onZurueck ?? () {}, onAbgeben: onAbgeben)),
  ));
  await t.pump(const Duration(milliseconds: 50));
}

/// Die freie Fläche in Einheiten der Szene, dazu Bildpunkte je Einheit.
(Rect, double) freieFlaeche(WidgetTester t) {
  final s = t.view.physicalSize / t.view.devicePixelRatio, u = math.sqrt(s.width * s.height) / 84;
  return (Rect.fromLTRB(16 / u, 104 / u, (s.width - 16) / u, (s.height - 112) / u), u);
}

/// Punkt in Hundertsteln der freien Fläche.
Offset stelle(WidgetTester t, double x, double y) {
  final s = t.view.physicalSize;
  return Offset(16 + (s.width - 32) * x / 100, 104 + (s.height - 104 - 112) * y / 100);
}

/// Lässt Bewegungen auslaufen, ohne auf eine laufende Uhr zu warten.
Future<void> warte(WidgetTester t, [int n = 8]) async {
  for (var i = 0; i < n; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}
