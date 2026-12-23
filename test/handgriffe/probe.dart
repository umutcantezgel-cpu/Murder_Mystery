import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/party/daten.dart';
import 'package:mordakte/stil/thema.dart';

/// Stellt einen Handgriff bildschirmfüllend auf.
Future<void> zeigeHandgriff(WidgetTester t, Map<String, Object?> szene, {PartyDaten? daten, ValueChanged<HandgriffErgebnis>? onFertig, VoidCallback? onZurueck, Size groesse = const Size(390, 844)}) async {
  t.view.physicalSize = groesse;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(
    theme: buildMordakteTheme(),
    locale: const Locale('de'),
    localizationsDelegates: L.localizationsDelegates,
    supportedLocales: L.supportedLocales,
    home: Scaffold(body: HandgriffSzene(szene: szene, daten: daten, onFertig: onFertig ?? (_) {}, onZurueck: onZurueck ?? () {})),
  ));
  await t.pump(const Duration(milliseconds: 50));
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
