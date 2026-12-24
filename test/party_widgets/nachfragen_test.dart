// „Deine Befragungen“ allein gespielt: Nach der ersten Frage bleiben die übrigen zum Nachfragen
// stehen, und jede bekommt ihre eigene Erwiderung (`nachfragen` in content/handgriffe/<akte>.json).
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/party/bildschirme/befragung.dart';
import 'package:mordakte/party/daten.dart';
import 'package:mordakte/party/gespraechsbuehne.dart';
import 'package:mordakte_core/mordakte_core.dart';

import 'hilfe.dart';

Map<String, Object?> _lies(String p) => jsonDecode(File(p).readAsStringSync()) as Map<String, Object?>;

final _daten = PartyDaten.aus(
  (p) => _lies('content/party/schlosskeller/$p'),
  _lies('content/scenarios/ravensmoor.json').cast<String, dynamic>(),
  handarbeit: _lies('content/handgriffe/schlosskeller.json'),
);

void main() {
  final fragen = {for (final b in _daten.texte.sammlung.befragungen.values) b.id: b.fragen};

  test('Zu jeder Frage gibt es genau eine Erwiderung, und keine verrät etwas', () {
    final namen = {for (final f in _daten.kanon.figuren) (f['name']! as String).split(' ').first};
    final alle = <String>{};
    expect(_lies('content/handgriffe/schlosskeller.json')['nachfragen'], hasLength(fragen.length));
    for (final MapEntry(key: id, value: liste) in fragen.entries) {
      final antworten = _daten.handarbeit!.erwiderungen(id);
      expect(antworten, hasLength(liste.length), reason: id);
      for (final e in antworten) {
        expect(e.text.length, inInclusiveRange(4, 130), reason: '$id: zwei, drei Zeilen auf dem Handy');
        expect(alle.add(e.text), isTrue, reason: 'Doppelt: ${e.text}');
        // Ein Name wäre schon ein Hinweis, und nicht jede Rolle ist an jedem Abend besetzt.
        for (final n in namen) {
          expect(RegExp('\\b$n\\b').hasMatch(e.text), isFalse, reason: '$id nennt $n');
        }
      }
    }
  });

  for (final (breite, schrift) in [(320.0, 1.0), (390.0, 2.0), (1280.0, 1.0)]) {
    testWidgets('Nachfragen bei $breite px / Schrift $schrift', (t) async {
      final s = neueSitzung(rollen: 20, solo: true, daten: _daten);
      spieleBis(s, PartyPhase.gespraeche);
      t.view.physicalSize = Size(breite, 844);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(MaterialApp(
        theme: ThemeData.dark(),
        builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(schrift)), child: child!),
        home: Scaffold(body: BefragungBildschirm(sitzung: s)),
      ));
      await t.pump();
      await erzaehlerVorbei(t);
      final k = s.befragungen.firstWhere((k) => k.pflicht);
      final antworten = _daten.handarbeit!.erwiderungen(k.id);
      Finder erwiderung(int i) => find.byWidgetPredicate((w) => w is Gesprochenes && w.text == antworten[i].text);
      Finder frage(int i) => find.descendant(of: find.byType(Antwortbalken), matching: find.text(k.fragen[i]));

      await antippen(t, find.byKey(ValueKey('wahl-${k.id}')));
      // Eine andere als die erste, damit Frage und Erwiderung wirklich zusammengehören.
      await antippen(t, frage(1));
      expect(erwiderung(1), findsOneWidget);
      expect(frage(1), findsNothing);
      final antwort = s.befragungVon(k.rolle)!.antwort!;
      for (final a in antwort) {
        expect(find.text(a), findsWidgets);
      }
      expect(t.takeException(), isNull);

      final stand = jsonEncode(s.abendstand);
      for (var i = 0; i < k.fragen.length; i++) {
        if (i == 1) continue;
        // Am Rechner mit der Zifferntaste, sonst mit einem Tipp.
        if (breite > 1000) {
          await t.sendKeyEvent(LogicalKeyboardKey.digit1);
          await t.pump();
        } else {
          await antippen(t, frage(i));
        }
        // Die Seite rollt zur neuen Erwiderung zurück.
        await t.pump();
        await t.pump(const Duration(milliseconds: 300));
        expect(erwiderung(i), findsOneWidget);
        expect(find.byType(Gesprochenes), findsOneWidget);
        for (final a in antwort) {
          expect(find.text(a), findsWidgets, reason: 'Was die Befragung ergab, bleibt stehen');
        }
      }
      expect(find.byType(Antwortbalken), findsNothing);
      expect(jsonEncode(s.abendstand), stand, reason: 'Nachfragen ändern nichts am Abend');
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
      s.dispose();
    });
  }
}
