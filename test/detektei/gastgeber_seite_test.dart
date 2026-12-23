// „Ideen für euren Abend“: Jede Akte hat Essen, Deko, Kleidung, Licht und Klang und eine schnelle
// Fassung, im Ton des Spiels und ohne Namen aus dem Fall. Der Zeitplan lässt sich abhaken und
// bleibt je Akte auf dem Gerät; alles zusammen gibt es als PDF.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/app/app.dart';
import 'package:mordakte/app/app_state.dart';
import 'package:mordakte/detektei/akten.dart';
import 'package:mordakte/detektei/gastgeber_seite.dart';
import 'package:mordakte/l10n/gen/app_localizations_de.dart';
import 'package:mordakte/l10n/gen/app_localizations_en.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte_core/mordakte_core.dart' show TextQuelle, Textpruefer;
import 'package:mordakte_core/party_druck.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _de = LDe();

Map<String, Object?> _json(String pfad) => (jsonDecode(File(pfad).readAsStringSync()) as Map).cast<String, Object?>();

List<String> get _akten => [for (final a in (_json('content/party/akten.json')['akten'] as List).cast<Map>()) a['id'] as String];

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('Jede Akte hat alle Abschnitte, im Ton des Spiels und ohne Namen aus dem Fall', () {
    final pruefer = Textpruefer(_json('content/party/textregeln.json'));
    final befunde = <String>[];
    for (final akte in _akten) {
      final z = Gastgeberzettel.ausJson(_json('content/party/zusatz/$akte/gastgeber.json'));
      expect(z.teile.keys, Gastgeberzettel.reihe, reason: akte);
      expect([for (final id in Gastgeberzettel.reihe) z.teile[id]!.length], [4, 3, 1, 1, 1], reason: akte);
      final figuren = _json('content/party/$akte/figuren.json');
      final namen = [
        for (final f in [...(figuren['figuren'] as List).cast<Map>(), figuren['opfer'] as Map])
          for (final wort in (f['name'] as String).split(' ')) if (wort.length > 3 && wort != 'Herr' && wort != 'Frau') wort,
      ];
      for (final (ort, text) in [('einleitung', z.einleitung), for (final e in z.teile.entries) for (final p in e.value) (e.key, '${p.name}. ${p.text}'), ('einladung', '${z.einladung!.text} ${z.einladung!.schluss}')]) {
        for (final b in pruefer.pruefe(TextQuelle(ort: '$akte $ort', text: text, vorlesen: false))) {
          befunde.add('$akte $ort: ${b.regel} „${b.auszug}“');
        }
        for (final n in namen) {
          if (RegExp('\\b$n\\b').hasMatch(text)) befunde.add('$akte $ort nennt $n');
        }
      }
    }
    expect(befunde, isEmpty, reason: befunde.join('\n'));
  });

  test('Das Blatt zum Ausdrucken passt in jeder Akte auf zwei Seiten', () async {
    Uint8List schrift(String n) => File('assets/fonts/$n').readAsBytesSync();
    final stil = DruckStil(regular: schrift('Inter-Regular.ttf'), fett: schrift('Inter-Bold.ttf'), schreibmaschine: schrift('SpecialElite-Regular.ttf'));
    for (final akte in _akten) {
      final z = Gastgeberzettel.ausJson(_json('content/party/zusatz/$akte/gastgeber.json'));
      for (final l in [_de, LEn()]) {
        final d = await gastgeberDatei(
          stil,
          fallTitel: akte,
          titel: l.gastgeber_titel,
          einleitung: z.einleitung,
          teile: [for (final id in Gastgeberzettel.reihe) (titel: id, punkte: z.teile[id]!)],
          planTitel: l.gastgeber_plan,
          plan: [for (final a in gastgeberPlan(l)) (wann: a.wann, schritte: [for (final (_, t) in a.schritte) t])],
        );
        expect(RegExp(r'/Type\s*/Page\b').allMatches(latin1.decode(d.bytes)).length, 2, reason: '$akte ${l.localeName}');
      }
    }
  });

  test('Der Zeitplan bleibt je Akte auf dem Gerät', () {
    final meta = MetaStore.memory();
    var gemeldet = 0;
    meta
      ..addListener(() => gemeldet++)
      ..setzeVorbereitet('siegel', 'einladen', true)
      ..setzeVorbereitet('siegel', 'einladen', true)
      ..setzeVorbereitet('siegel', 'fragen', true)
      ..setzeVorbereitet('siegel', 'fragen', false);
    expect(meta.vorbereitet('siegel'), {'einladen'});
    expect(meta.vorbereitet('ravensmoor'), isEmpty);
    expect(gemeldet, 3, reason: 'Ein zweites Mal dasselbe meldet nichts');
  });

  for (final (breite, schrift) in [(320.0, 2.0), (390.0, 1.0), (1280.0, 1.0)]) {
    testWidgets('Von der Akte zu den Ideen und abhaken: ${breite.round()} breit, Schrift $schrift', (t) async {
      t.view.physicalSize = Size(breite, 844);
      t.view.devicePixelRatio = 1;
      t.platformDispatcher.textScaleFactorTestValue = schrift;
      addTearDown(t.view.reset);
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      final state = AppState(meta: MetaStore.memory()..name = 'Test', scenarios: const {});
      await t.runAsync(() async {
        await AktenKatalog.laden();
        await AkteAuszug.laden('ravensmoor');
        await Gastgeberzettel.laden('ravensmoor');
      });
      await t.pumpWidget(MordakteApp(app: state, initialLocation: '/akte/ravensmoor'));
      Future<void> bis(Finder f) async {
        for (var i = 0; i < 200 && f.evaluate().isEmpty; i++) {
          await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 25)));
          await t.pump(const Duration(milliseconds: 30));
        }
        await t.pump(const Duration(milliseconds: 400));
      }

      final knopf = find.text(_de.gastgeber_ansehen);
      await bis(knopf);
      await t.ensureVisible(knopf);
      await t.pump(const Duration(milliseconds: 400));
      await t.tap(knopf);
      final schritt = find.byKey(const ValueKey('schritt-einladen'));
      await bis(schritt);
      expect(find.text('Moor im Glas'), findsOneWidget);
      await t.ensureVisible(schritt);
      await t.pump(const Duration(milliseconds: 400));
      await t.tap(schritt);
      await t.pump();
      expect(state.meta.vorbereitet('ravensmoor'), {'einladen'});
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox.shrink());
      await t.pump(const Duration(seconds: 1));
    });
  }
}
