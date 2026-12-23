import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/klang/aufnahmen.dart';
import 'package:mordakte/klang/kostprobe.dart';
import 'package:mordakte/klang/regie.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/stil/stil.dart' show MKnopf;

void main() {
  final verzeichnis = {
    for (final e in (jsonDecode(File('assets/klang/stimme/index.json').readAsStringSync()) as Map<String, dynamic>).entries) e.key: (e.value as Map).cast<String, int>(),
  };
  tearDown(() => Aufnahmen.instanz.verzeichnis = const {});

  test('Zu jeder Akte gibt es eine Kostprobe, und alles darin ist aufgenommen', () {
    Aufnahmen.instanz.verzeichnis = verzeichnis;
    expect(kostproben.keys.toSet(), akteKlang.keys.toSet());
    for (final akte in kostproben.keys) {
      expect(KostprobeKnopf.gibtEs(akte), isTrue, reason: akte);
    }
  });

  testWidgets('Ohne Aufnahmen gibt es den Knopf nicht, sonst hält ein zweiter Tipp an', (t) async {
    Widget seite() => MaterialApp(localizationsDelegates: L.localizationsDelegates, supportedLocales: L.supportedLocales, locale: const Locale('de'), home: Scaffold(body: KostprobeKnopf(key: UniqueKey(), akte: 'siegel')));
    await t.pumpWidget(seite());
    expect(find.byType(MKnopf), findsNothing);
    Aufnahmen.instanz.verzeichnis = verzeichnis;
    await t.pumpWidget(seite());
    expect(find.text('Kostprobe anhören'), findsOneWidget);
    // Ohne Tonausgabe (Test) endet die Vorstellung sofort, der Knopf bleibt.
    await t.tap(find.byType(MKnopf));
    await t.pump();
    await t.pump();
    expect(find.text('Kostprobe anhören'), findsOneWidget);
  });
}
