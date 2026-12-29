import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/app/tastatur.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../../tool/ermittlung/tasten.dart';
import '../abend/online_hilfe.dart' show zeigeImThema;

/// Milo auf der Treppe, aus dem ersten Kapitel: Ton treffen, Gesicht lesen, schweigen.
void main() {
  testWidgets('Befragen geht am Controller: antworten, ertappen, schweigen', (t) async {
    final kapitel = jsonDecode(File('content/ermittlung/geschichte/01.json').readAsStringSync()) as Map;
    final szene = ((kapitel['raetsel'] as List).firstWhere((r) => (r as Map)['id'] == 'r_milo1') as Map)['szene'] as Map<String, dynamic>;
    HandgriffErgebnis? ergebnis;
    await zeigeImThema(
      t,
      (_) => Tastatur(
        zurueck: () async => false,
        child: Scaffold(body: HandgriffSzene(szene: szene, wer: (name: 'Milo', rolle: '', look: LookDef.fromJson(const {})), onFertig: (e) => ergebnis = e, onZurueck: () {})),
      ),
      groesse: const Size(1280, 720),
    );
    await t.pump(const Duration(milliseconds: 400));
    Future<void> eingabe([Duration halten = const Duration(milliseconds: 60)]) async {
      await t.sendKeyDownEvent(LogicalKeyboardKey.enter);
      await t.pump(halten);
      await t.sendKeyUpEvent(LogicalKeyboardKey.enter);
      await t.pump(const Duration(milliseconds: 400));
    }

    for (final schritt in (szene['schritte'] as List).cast<Map<String, dynamic>>()) {
      switch (schritt['art']) {
        case 'ton':
          final gut = (schritt['antworten'] as List).cast<Map<String, dynamic>>().firstWhere((a) => a['gut'] == 2);
          expect(await geheZu(t, find.textContaining(gut['text'] as String)), isTrue);
          await eingabe();
        case 'gesicht':
          // Erst reden alle Sätze nacheinander, dann stehen sie zur Wahl.
          for (var i = 0; i < 30; i++) {
            await t.pump(const Duration(seconds: 1));
          }
          final falsch = (schritt['saetze'] as List).cast<Map<String, dynamic>>().firstWhere((s) => s['verrat'] != null);
          expect(await geheZu(t, find.textContaining(falsch['text'] as String)), isTrue);
          await eingabe();
        case 'schweigen':
          await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
          await t.sendKeyDownEvent(LogicalKeyboardKey.enter);
          for (var i = 0; i < 80; i++) {
            await t.pump(const Duration(milliseconds: 100));
          }
          await t.sendKeyUpEvent(LogicalKeyboardKey.enter);
          await t.pump(const Duration(milliseconds: 400));
      }
      expect(find.text('Weiter'), findsOneWidget, reason: '${schritt['art']}');
      await eingabe();
    }
    await eingabe();
    expect(ergebnis?.guete, 3);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 6));
  });

  testWidgets('Wer beim Schweigen immer weiter drückt, bleibt nicht hängen', (t) async {
    HandgriffErgebnis? ergebnis;
    const szene = {
      'handgriff': 'befragen',
      'schritte': [
        {'art': 'schweigen', 'text': 'Milo stockt.', 'zeilen': ['Was ist?'], 'antwort': 'Genau, sagt Milo.', 'satz': 'Gut, ich sage es.', 'sekunden': 5},
      ],
      'satz': 'Also, es war so.',
    };
    await zeigeImThema(
      t,
      (_) => Tastatur(
        zurueck: () async => false,
        child: Scaffold(body: HandgriffSzene(szene: szene, wer: (name: 'Milo', rolle: '', look: LookDef.fromJson(const {})), onFertig: (e) => ergebnis = e, onZurueck: () {})),
      ),
      groesse: const Size(1280, 720),
    );
    await t.pump(const Duration(milliseconds: 400));
    // Zweimal bricht der nächste Druck das Schweigen, und danach steht wieder da, was zu tun ist.
    for (var i = 0; i < 2; i++) {
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pump(const Duration(milliseconds: 100));
      await t.pump(const Duration(milliseconds: 600));
      expect(find.textContaining('Warte einfach ab'), findsOneWidget);
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pump(const Duration(milliseconds: 600));
      expect(find.textContaining('Halte den Knopf gedrückt'), findsOneWidget);
    }
    // Beim dritten Mal geht es weiter, egal wie oft man drückt.
    for (var i = 0; i < 40 && find.text('Weiter').evaluate().isEmpty; i++) {
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pump(const Duration(milliseconds: 300));
    }
    expect(find.text('Gut, ich sage es.'), findsOneWidget);
    for (var i = 0; i < 4 && ergebnis == null; i++) {
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pump(const Duration(milliseconds: 400));
    }
    expect(ergebnis?.guete, 1);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 6));
  });

  testWidgets('Redet die Person weiter, während ein Fenster offen ist, bleibt die Wahl im Fenster', (t) async {
    const szene = {
      'handgriff': 'befragen',
      'schritte': [
        {
          'art': 'gesicht',
          'saetze': [
            {'text': 'Ich war oben.', 'miene': 'ruhig'},
            {'text': 'Ich war allein.', 'miene': 'ruhig', 'verrat': 'nervoes'},
          ],
          'antwort': 'Gut, nicht allein.',
        },
      ],
      'satz': 'Also, es war so.',
    };
    final fenster = FocusNode();
    addTearDown(fenster.dispose);
    late BuildContext seite;
    await zeigeImThema(
      t,
      (_) => Tastatur(
        zurueck: () async => false,
        child: Scaffold(
          body: Builder(builder: (c) {
            seite = c;
            return HandgriffSzene(szene: szene, wer: (name: 'Milo', rolle: '', look: LookDef.fromJson(const {})), onFertig: (_) {}, onZurueck: () {});
          }),
        ),
      ),
      groesse: const Size(1280, 720),
    );
    await t.pump(const Duration(milliseconds: 400));
    showDialog<void>(context: seite, builder: (_) => Dialog(child: TextButton(focusNode: fenster, autofocus: true, onPressed: () {}, child: const Text('Pause')))).ignore();
    for (var i = 0; i < 20; i++) {
      await t.pump(const Duration(seconds: 1));
    }
    expect(find.textContaining('Ich war oben.'), findsOneWidget, reason: 'Die Sätze stehen schon zur Wahl.');
    expect(fenster.hasPrimaryFocus, isTrue);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 6));
  });
}
