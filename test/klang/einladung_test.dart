import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/klang/einladung.dart';
import 'package:mordakte/klang/regie.dart' show akteKlang;
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/party/datei_knopf.dart';

void main() {
  test('Jede Akte mit eigener Musik hat eine Einladung, kurz genug für jeden Messenger', () {
    for (final akte in akteKlang.keys) {
      final f = File(EinladungKnopf.pfad(akte));
      expect(f.existsSync(), isTrue, reason: akte);
      expect(f.lengthSync(), lessThan(500 * 1000), reason: akte);
    }
  });

  testWidgets('Der Zettel klappt auf und bietet die Datei an; ohne Einladung fehlt der Knopf', (t) async {
    Widget seite(String akte) => MaterialApp(
          localizationsDelegates: L.localizationsDelegates,
          supportedLocales: L.supportedLocales,
          locale: const Locale('de'),
          home: Scaffold(body: EinladungKnopf(key: ValueKey(akte), akte: akte, titel: 'Ravensmoor')),
        );
    await t.runAsync(EinladungKnopf.alle);
    await t.pumpWidget(seite('gibt_es_nicht'));
    await t.pump();
    expect(find.byType(TextButton), findsNothing);
    await t.pumpWidget(seite('ravensmoor'));
    await t.pump();
    expect(find.byType(DateiKnopf), findsNothing);
    await t.tap(find.text('Gäste einladen'));
    await t.pump();
    expect(find.text('Einladung anhören'), findsOneWidget);
    expect(find.byType(DateiKnopf), findsOneWidget);
  });
}
