import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/klang/aufnahmen.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/party/blatt_stimme.dart';
import 'package:mordakte/party/stimme.dart';

class _Stimme extends Stimme {
  final gesagt = <String>[];
  Completer<bool>? _laeuft;

  @override
  bool get verfuegbar => true;

  @override
  Future<bool> sprich(String text) async => true;

  @override
  Future<bool> sprichAussage(String akte, String kennung, String text) {
    gesagt.add('$akte/$kennung: $text');
    return (_laeuft = Completer<bool>()).future;
  }

  @override
  void stopp() {
    gesagt.add('still');
    _laeuft?.complete(false);
  }
}

void main() {
  testWidgets('Ein Nachspiel liest vor, hält auf Tippen an und schweigt, wenn das Blatt verschwindet', (t) async {
    final stimme = _Stimme();
    Stimme.testStimme = () => stimme;
    addTearDown(() => Stimme.testStimme = null);
    addTearDown(() => Aufnahmen.instanz.verzeichnis = const {});
    Widget blatt(String pfad) => MaterialApp(
          localizationsDelegates: L.localizationsDelegates,
          supportedLocales: L.supportedLocales,
          home: Scaffold(body: BlattStimme.nachspiel(akte: 'ravensmoor', pfad: pfad, titel: 'Ein Brief', zeilen: const ['Liebe Detektei!', 'Es ist still.'], satz: 'Ihre Tilly.')),
        );
    const text = 'Ein Brief. Liebe Detektei! Es ist still. Ihre Tilly.';
    Aufnahmen.instanz.verzeichnis = {
      'ravensmoor': {'nachspiel_witwe': Aufnahmen.pruefsumme(text)},
    };

    await t.pumpWidget(blatt('butler'));
    expect(find.byType(TextButton), findsNothing, reason: 'ohne Aufnahme kein Knopf');

    await t.pumpWidget(blatt('witwe'));
    await t.tap(find.text('Vorlesen'));
    await t.pump();
    expect(stimme.gesagt, ['ravensmoor/nachspiel_witwe: $text']);
    await t.tap(find.text('Anhalten'));
    await t.pump();
    expect(find.text('Vorlesen'), findsOneWidget);

    await t.tap(find.text('Vorlesen'));
    await t.pump();
    await t.pumpWidget(const SizedBox());
    expect(stimme.gesagt.last, 'still');
  });
}
