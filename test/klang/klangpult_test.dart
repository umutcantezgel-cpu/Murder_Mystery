import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/klang/aufnahmen.dart';
import 'package:mordakte/klang/klangpult.dart';
import 'package:mordakte/klang/regie.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/party/kammer_laden.dart';
import 'package:mordakte/party/stimme.dart';
import 'package:mordakte_core/party_druck.dart' show KammerErzaehlerheft;

class _Stimme extends Stimme {
  final gesagt = <String>[];
  Completer<bool>? _laeuft;

  @override
  bool get verfuegbar => false;

  @override
  Future<bool> sprich(String text) async => false;

  @override
  Future<bool> sprichAussage(String akte, String kennung, String text) {
    gesagt.add(kennung);
    return (_laeuft = Completer<bool>()).future;
  }

  @override
  void stopp() {
    gesagt.add('still');
    _laeuft?.complete(false);
    _laeuft = null;
  }
}

void main() {
  testWidgets('Das Klangpult stellt die Musik zum Schritt und liest vor, was das Erzählerheft vorgibt', (t) async {
    t.view.physicalSize = const Size(390, 1900);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final heft = (await t.runAsync<KammerErzaehlerheft>(() async => (await kammerInhaltLaden()).erzaehlerheft))!;
    final stimme = _Stimme();
    Stimme.testStimme = () => stimme;
    addTearDown(() => Stimme.testStimme = null);
    addTearDown(() => Aufnahmen.instanz.verzeichnis = const {});
    final l = await L.delegate.load(const Locale('de'));
    final schritte = pultSchritte(l, 'schlosskeller', heft, 'w');
    final texte = {for (final s in schritte) for (final v in s.vortraege) v.kennung: v.text};
    expect(texte['kammer.auftrag.w'], contains('die Detektivin'));
    expect(texte.values.where((x) => x.contains('{')), isEmpty);
    Aufnahmen.instanz.verzeichnis = {
      'schlosskeller': {for (final e in texte.entries) e.key: Aufnahmen.pruefsumme(e.value)},
    };

    await t.pumpWidget(MaterialApp(
      localizationsDelegates: L.localizationsDelegates,
      supportedLocales: L.supportedLocales,
      locale: const Locale('de'),
      home: KlangpultSeite(akte: 'schlosskeller', heft: heft, detektiv: 'w'),
    ));
    final regie = Musikregie.instanz;
    await t.tap(find.text('Anklage'));
    await t.pump();
    expect(regie.bild.musik, 'anklage');

    // Im Tat-Moment schweigt die Musik, und das Hörspiel lässt sich anhalten.
    await t.tap(find.text('Der Tat-Moment'));
    await t.pump();
    expect((regie.bild.musik, regie.bild.atmosphaere), (null, 'atmo_keller'));
    await t.tap(find.text('Hörspiel starten'));
    await t.pump();
    expect(stimme.gesagt, ['kammer.tatmoment']);
    await t.tap(find.text('Anhalten'));
    await t.pump();
    expect(stimme.gesagt.last, 'still');
    expect(find.text('Hörspiel starten'), findsOneWidget);

    // Zur Runde gehört eine Uhr mit einer halben Stunde.
    expect(find.text('30:00'), findsNothing);
    await t.tap(find.text('Runde 3'));
    await t.pump();
    expect(find.text('30:00'), findsOneWidget);

    await t.pumpWidget(const SizedBox());
    expect(regie.bild.musik, 'detektei');
  });
}
