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
}
