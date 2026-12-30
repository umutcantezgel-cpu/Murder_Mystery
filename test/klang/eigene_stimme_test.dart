import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/bausteine.dart';
import 'package:mordakte/ermittlung/kapitel.dart';
import 'package:mordakte/klang/aufnahmen.dart';
import 'package:mordakte/klang/eigene_stimme.dart';
import 'package:mordakte/klang/kapitelstimme.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

Uint8List _band(List<String> zeilen) {
  final kopf = utf8.encode(jsonEncode({for (final (i, z) in zeilen.indexed) '${Aufnahmen.pruefsumme(z)}': [i * 10, 10, 900]}));
  return Uint8List.fromList([...Uint8List(4)..buffer.asByteData().setUint32(0, kopf.length, Endian.little), ...kopf, ...Uint8List(zeilen.length * 10)]);
}

void main() {
  test('Die Stimme passt zum Gesicht, bis man selbst eine wählt', () {
    final meta = MetaStore.memory();
    expect(meta.eigeneStimme, 'dunkel');
    meta.loadout = meta.loadout.mit(gesicht: const Gesicht(weich: true));
    expect(meta.eigeneStimme, 'hell');
    meta.eigeneStimme = 'stumm';
    meta.loadout = meta.loadout.mit(gesicht: const Gesicht());
    expect(meta.eigeneStimme, 'stumm');
  });

  test('Im Büro heißt man „du“ und klingt genauso', () {
    final s = Kapitelstimme.aus('buero', _band(['ich: Und wer?']));
    expect(s.hat('du', 'Und wer?'), isTrue);
    expect(s.hat(null, 'Und wer?'), isFalse);
    s.dispose();
  });

  testWidgets('Wer eine Stimme hat, fragt erst selbst, dann kommt die Antwort', (tester) async {
    for (final stimme in [Kapitelstimme.aus('x', _band(['ich: Wo waren Sie?'])), Kapitelstimme.stumm('x')]) {
      final gezeigt = <String?>[];
      await tester.pumpWidget(MaterialApp(
        key: UniqueKey(),
        locale: const Locale('de'),
        localizationsDelegates: L.localizationsDelegates,
        supportedLocales: L.supportedLocales,
        home: Lesung(
          zeilen: const [Zeile('Im Garten.', wer: 'pell')],
          davor: const Zeile('Wo waren Sie?', wer: 'ich'),
          stimme: stimme,
          onZeile: (z) => gezeigt.add(z?.wer),
          sprecher: (w) => (name: w, rolle: '', look: const LookDef()),
          ich: (name: 'Du', rolle: '', look: const LookDef()),
          onFertig: () {},
        ),
      ));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(gezeigt.whereType<String>().last, 'pell');
      expect(gezeigt.first, stimme.gibtEs ? 'ich' : 'pell');
      expect(find.textContaining('Im Garten.'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
      stimme.dispose();
    }
  });

  test('Beide Stimmen sagen dasselbe, und der Probesatz ist dabei', () {
    final arb = jsonDecode(File('lib/l10n/app_de.arb').readAsStringSync()) as Map;
    for (final s in ['hell', 'dunkel']) {
      final probe = Kapitelstimme.aus('probe', File('assets/klang/stimme/ich_$s/probe.band').readAsBytesSync());
      expect(probe.hat('ich', arb['stimme_probe'] as String), isTrue, reason: s);
      probe.dispose();
    }
    Set<String> dateien(String s) => {for (final f in Directory('assets/klang/stimme/ich_$s').listSync()) f.uri.pathSegments.last};
    expect(dateien('hell'), dateien('dunkel'));
  }, skip: !File('assets/klang/stimme/ich_hell/probe.band').existsSync());

  test('Zwischenrufe: jeder kommt dran, keiner zweimal hintereinander', () {
    const alle = 'a|b|c|d';
    final runde = [for (var i = 0; i < 40; i++) Eigenrufe.zieh(alle)];
    for (var i = 0; i < 40; i += 4) {
      expect(runde.sublist(i, i + 4).toSet(), {'a', 'b', 'c', 'd'});
    }
    for (var i = 1; i < 40; i++) {
      expect(runde[i], isNot(runde[i - 1]));
    }
    expect([Eigenrufe.zieh('x'), Eigenrufe.zieh('x')], ['x', 'x']);
  });
}
