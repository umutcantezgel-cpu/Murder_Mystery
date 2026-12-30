// Gibt bei jedem Rätsel mit gespeicherter Lösung (Schloss, Scheibe, Fäden, Stempel) genau diese Lösung ein und drückt auf „Prüfen“.
// Fängt Lösungen ab, die daneben zählen oder sich gar nicht einstellen lassen: Dann steckte man im Kapitel fest.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/faeden.dart';
import 'package:mordakte/handgriffe/raetsel_szene.dart';
import 'package:mordakte/handgriffe/reihe.dart';
import 'package:mordakte/handgriffe/scheibe.dart';
import 'package:mordakte/handgriffe/stempel.dart';
import 'package:mordakte/handgriffe/zahlenschloss.dart';

import '../handgriffe/probe.dart';

void main() {
  final akten = <String, List<(String, Map<String, Object?>)>>{};
  final index = jsonDecode(File('content/ermittlung/index.json').readAsStringSync()) as Map;
  for (final k in {...(index['kapitel'] as List).cast<String>(), ...(index['wartet'] as Map? ?? const {}).values.cast<String>()}) {
    final i = k.lastIndexOf('_'), akte = k.substring(0, i), datei = 'content/ermittlung/$akte/${k.substring(i + 1)}.json';
    for (final r in ((jsonDecode(File(datei).readAsStringSync()) as Map)['raetsel'] as List? ?? const []).cast<Map<String, Object?>>()) {
      if (raetselSzene(r['art']! as String, r) != null) (akten[akte] ??= []).add((k, r));
    }
  }

  for (final MapEntry(key: akte, value: raetsel) in akten.entries) {
    testWidgets('$akte: ${raetsel.length} Lösungen gelten', (t) async {
      for (final (kapitel, r) in raetsel) {
        final szene = raetselSzene(r['art']! as String, r)!, wo = '$kapitel ${r['id']}';
        var fertig = 0;
        await zeigeHandgriff(t, szene, schluessel: ValueKey(wo), groesse: const Size(1440, 900), onFertig: (e) => fertig += e.geschafft ? 1 : 0);
        dynamic zustand(Type was) => t.state(find.byType(was));
        Future<void> pfeil(LogicalKeyboardKey k) async {
          await t.sendKeyEvent(k, character: '');
          await t.pump(const Duration(milliseconds: 10));
        }

        final z = zustand(switch (szene['handgriff']) { 'stempel' => StempelDruecken, 'faeden' => FadenSpannen, 'zahlenschloss' => Zahlenschloss, 'reihe' => ReiheLegen, _ => Geheimscheibe });
        bool gilt() => (z.bereit as bool) && (z.richtig as bool);
        expect(gilt(), isFalse, reason: '$wo ist schon gelöst, bevor man etwas tut');
        switch (szene['handgriff']) {
          case 'stempel':
            for (final n in (r['loesung']! as List).cast<int>()) {
              z.tippeAn(n);
            }
          case 'faeden':
            final n = (z.stand as List).length;
            for (var i = 0; i < n; i++) {
              z.tippeAn(i);
              z.tippeAn(n + i);
            }
          case 'reihe':
            for (var i = 0; i < (z.stand as List).length; i++) {
              final dort = (z.stand as List)[i] as int;
              if (dort == i) continue;
              z.tippeAn(i);
              z.tippeAn(dort);
              await warte(t, 1);
            }
          case 'zahlenschloss':
            for (final b in '${r['loesung']}'.toUpperCase().characters) {
              await t.sendKeyEvent(LogicalKeyboardKey.keyA, character: b);
              await t.pump(const Duration(milliseconds: 10));
            }
          default:
            for (var i = 0; i < 40 && !gilt(); i++) {
              await pfeil(LogicalKeyboardKey.arrowRight);
            }
        }
        await warte(t, 3);
        expect(gilt(), isTrue, reason: '$wo nimmt die gespeicherte Lösung nicht an');
        await t.tap(find.byKey(const Key('handgriff-pruefen')));
        for (var i = 0; i < 80 && fertig == 0; i++) {
          await warte(t, 1);
        }
        expect(fertig, 1, reason: '$wo geht nach der richtigen Lösung nicht weiter');
      }
    });
  }
}
