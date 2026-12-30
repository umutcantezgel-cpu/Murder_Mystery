import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/klang/aufnahmen.dart';
import 'package:mordakte/geraet/stimmlager.dart';
import 'package:mordakte/klang/tagesfall_stimme.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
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
    gesagt.add('$akte/$kennung');
    return (_laeuft = Completer<bool>()).future;
  }

  void zuEnde() => _laeuft?.complete(true);

  @override
  void stopp() {
    gesagt.add('still');
    _laeuft?.complete(false);
  }
}

void main() {
  final fall = TagesfallStimme.fall('mantel', titel: 'Der Mantel', text: 'Es regnet.', frage: 'Wer lügt?', leute: [
    ('Nadja', 'Gast', 'Ich war hier.'),
    ('Olaf', 'Wirt', 'Ich nicht.'),
  ]);

  Widget seite(Widget kind) => MaterialApp(
    localizationsDelegates: L.localizationsDelegates,
    supportedLocales: L.supportedLocales,
    locale: const Locale('de'),
    home: Scaffold(body: kind),
  );

  late _Stimme stimme;
  setUp(() {
    stimme = _Stimme();
    Stimme.testStimme = () => stimme;
    Aufnahmen.instanz.verzeichnis = {
      'tagesfall': {for (final (k, t) in [...fall, ('mantel.tipp', 'Sieh hin.')]) k: Aufnahmen.pruefsumme(t)},
    };
  });
  tearDown(() {
    Stimme.testStimme = null;
    Aufnahmen.instanz.verzeichnis = const {};
  });

  testWidgets('Der Fall des Tages: erst der Absatz, dann die Befragten nacheinander, Tippen hält an', (t) async {
    expect(fall.first.$2, 'Der Mantel. Es regnet. Wer lügt?');
    expect(fall[1], ('mantel.0', 'Nadja: Gast. Ich war hier.'));
    final spricht = <int?>[];
    await t.pumpWidget(seite(TagesfallStimme(folge: fall, onSpricht: spricht.add)));
    await t.tap(find.text('Vorlesen'));
    await t.pump();
    stimme.zuEnde();
    await t.pump();
    stimme.zuEnde();
    await t.pump();
    expect(stimme.gesagt, ['tagesfall/mantel', 'tagesfall/mantel.0', 'tagesfall/mantel.1']);
    await t.tap(find.text('Anhalten'));
    await t.pump();
    expect(spricht, [0, 1, 2, null]);
    expect(find.text('Vorlesen'), findsOneWidget);
  });

  testWidgets('Fällt der Verdacht mitten im Vorlesen, bricht der Fall ab und der Hinweis kommt', (t) async {
    Widget blatt({required bool irrtum}) => seite(Column(children: [
      TagesfallStimme(folge: fall),
      if (irrtum) TagesfallStimme(folge: TagesfallStimme.tipp('mantel', 'Sieh hin.'), gleich: true, knopf: false),
    ]));
    await t.pumpWidget(blatt(irrtum: false));
    await t.tap(find.text('Vorlesen'));
    await t.pump();
    await t.pumpWidget(blatt(irrtum: true));
    await t.pump();
    expect(stimme.gesagt, ['tagesfall/mantel', 'still', 'tagesfall/mantel.tipp']);
    expect(find.text('Vorlesen'), findsOneWidget);
  });

  testWidgets('Auf dem Handy kommt der Knopf, sobald die Stimmen aus dem Netz da sind', (t) async {
    var da = false;
    Aufnahmen.instanz.da = (_) => da;
    addTearDown(() => Aufnahmen.instanz.da = null);
    addTearDown(() => Stimmlager.instanz.sprache = 'de');
    await t.pumpWidget(seite(TagesfallStimme(folge: fall)));
    expect(find.text('Vorlesen'), findsNothing);
    da = true;
    // Jede Änderung im Lager sagt Bescheid.
    Stimmlager.instanz.sprache = 'en';
    await t.pump();
    expect(find.text('Vorlesen'), findsOneWidget);
  });

  testWidgets('Der Hinweis liest von selbst und ohne Knopf; ohne Aufnahme bleibt es still', (t) async {
    await t.pumpWidget(seite(TagesfallStimme(folge: TagesfallStimme.tipp('mantel', 'Sieh hin.'), gleich: true, knopf: false)));
    await t.pump();
    expect(find.byType(TextButton), findsNothing);
    expect(stimme.gesagt, ['tagesfall/mantel.tipp']);
    await t.pumpWidget(seite(TagesfallStimme(key: const ValueKey(2), folge: TagesfallStimme.loesung('mantel', 'Es war Olaf.'), gleich: true)));
    await t.pump();
    expect(stimme.gesagt, ['tagesfall/mantel.tipp', 'still']);
    expect(find.byType(TextButton), findsNothing);
  });
}
