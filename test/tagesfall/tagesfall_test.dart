// Fall des Tages: Jeder kurze Fall ist vollständig, in beiden Sprachen und im Ton des Spiels. Der Tag
// bestimmt den Fall, zwei Versuche gibt es, und was gespielt ist, bleibt gespielt.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/app/app.dart';
import 'package:mordakte/app/app_state.dart';
import 'package:mordakte/l10n/gen/app_localizations_de.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/party/teilen.dart';
import 'package:mordakte/tagesfall/tagesfall.dart';
import 'package:mordakte_core/mordakte_core.dart' show TextQuelle, Textpruefer;
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _de = LDe();

Map<String, Object?> _json(String pfad) => (jsonDecode(File(pfad).readAsStringSync()) as Map).cast<String, Object?>();

List<Kurzfall> get _faelle => [for (final f in (_json(Tagesfall.datei)['faelle'] as List).cast<Map<String, Object?>>()) Kurzfall.ausJson(f)];

Future<void> _bis(WidgetTester t, Finder f) async {
  for (var i = 0; i < 200 && f.evaluate().isEmpty; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 25)));
    await t.pump(const Duration(milliseconds: 30));
  }
  await t.pump(const Duration(milliseconds: 400));
}

Future<void> _tippe(WidgetTester t, Finder f) async {
  await t.ensureVisible(f);
  await t.pump(const Duration(milliseconds: 300));
  await t.tap(f);
  await t.pump(const Duration(milliseconds: 400));
}

Future<AppState> _oeffne(WidgetTester t, String ort, {double breite = 390, double schrift = 1, MetaStore? meta}) async {
  t.view.physicalSize = Size(breite, 844);
  t.view.devicePixelRatio = 1;
  t.platformDispatcher.textScaleFactorTestValue = schrift;
  addTearDown(t.view.reset);
  addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
  final state = AppState(meta: meta ?? (MetaStore.memory()..name = 'Test'), scenarios: const {});
  await t.runAsync(() async {
    await rootBundle.loadString(Tagesfall.datei);
    await t.pumpWidget(MordakteApp(app: state, initialLocation: ort));
  });
  return state;
}

Future<void> _zu(WidgetTester t) async {
  await t.pumpWidget(const SizedBox.shrink());
  await t.pump(const Duration(seconds: 1));
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    Tagesfall.jetzt = () => DateTime(2027, 1, 10, 9);
  });
  tearDown(() {
    Tagesfall.jetzt = DateTime.now;
    teilenUeber = (p) => SharePlus.instance.share(p);
  });

  test('Jeder Fall ist vollständig, auf Englisch da und im Ton des Spiels', () {
    final pruefer = Textpruefer(_json('content/party/textregeln.json'));
    final tafel = _json('content/sprachen/en/tagesfall.json')['texte'] as Map;
    final faelle = _faelle, befunde = <String>[];
    expect(faelle.length, greaterThanOrEqualTo(31), reason: 'Ein Monat ohne Wiederholung');
    expect({for (final f in faelle) f.id}, hasLength(faelle.length));
    for (final f in faelle) {
      expect(f.personen, hasLength(3), reason: f.id);
      expect({for (final p in f.personen) p.name}, hasLength(3), reason: f.id);
      expect(f.loesung, inInclusiveRange(0, 2), reason: f.id);
      for (final text in [f.titel, f.ort, f.text, f.frage, f.tipp, f.erklaerung, for (final p in f.personen) ...[p.beschreibung, p.aussage]]) {
        if (!tafel.containsKey(text)) befunde.add('${f.id}: ohne Englisch: $text');
        for (final b in pruefer.pruefe(TextQuelle(ort: f.id, text: text, vorlesen: true))) {
          befunde.add('${f.id}: ${b.regel} „${b.auszug}“');
        }
      }
      // Der Hinweis hilft, aber er nennt niemanden.
      for (final p in f.personen) {
        if (RegExp('\\b${p.name}\\b').hasMatch(f.tipp)) befunde.add('${f.id}: Der Hinweis nennt ${p.name}');
      }
    }
    // Die gesuchte Person steht nicht immer am selben Platz.
    for (var i = 0; i < 3; i++) {
      expect(faelle.where((f) => f.loesung == i).length, greaterThan(faelle.length ~/ 5));
    }
    expect(befunde, isEmpty, reason: befunde.join('\n'));
  });

  test('Der Tag bestimmt den Fall, reihum und über die Zeitumstellung hinweg', () {
    final faelle = _faelle;
    final start = DateTime(2027, 3, 1);
    final folge = [for (var i = 0; i < faelle.length; i++) Tagesfall.fuer(faelle, DateTime(start.year, start.month, start.day + i, 23, 30)).id];
    expect(folge.toSet(), hasLength(faelle.length));
    expect(Tagesfall.fuer(faelle, DateTime(2027, 3, 1, 0, 5)).id, folge.first);
    expect(Tagesfall.fuer(faelle, start, gespielt: 'kirschen').id, 'kirschen');
    expect(Tagesfall.ausKennung('2027-01-04'), DateTime.utc(2027, 1, 4));
    for (final k in [null, 'quark', '2027-01-11', '2027-01-03']) {
      expect(Tagesfall.ausKennung(k), isNull, reason: '$k');
    }
  });

  test('Der erste Versuch zählt, und die Serie reißt erst nach einem verpassten Tag', () {
    final m = MetaStore.memory();
    final heute = DateTime(2027, 1, 10);
    expect(m.tagesserie(heute), 0);
    m
      ..setzeTagesfall('2027-01-07', 'a', 2)
      ..setzeTagesfall('2027-01-08', 'b', 1)
      ..setzeTagesfall('2027-01-09', 'c', 2)
      ..setzeTagesfall('2027-01-09', 'c', 0);
    expect(m.tagesfall('2027-01-09'), (fall: 'c', ergebnis: 2));
    expect(m.tagesserie(heute), 3, reason: 'Heute ist noch offen');
    expect(m.tagesserie(DateTime(2027, 1, 11)), 0, reason: 'Der zehnte fehlt');
    m.setzeTagesfall('2027-01-10', 'd', 0);
    expect(m.tagesserie(heute), 0, reason: 'Heute entwischt');
  });

  testWidgets('Vom Schreibtisch: erst daneben, dann mit Hinweis gelöst, dann weitergeben', (t) async {
    final geteilt = <ShareParams>[];
    teilenUeber = (p) async {
      geteilt.add(p);
      return const ShareResult('ok', ShareResultStatus.success);
    };
    final f = Tagesfall.fuer(_faelle, DateTime(2027, 1, 10));
    final state = await _oeffne(t, '/');
    final los = find.text(_de.tagesfall_loesen);
    await _bis(t, los);
    await _tippe(t, los);
    await _bis(t, find.byKey(const ValueKey('zeuge-0')));
    expect(find.text(f.text), findsOneWidget);
    expect(find.text(f.erklaerung), findsNothing);

    final falsch = (f.loesung + 1) % 3;
    await _tippe(t, find.byKey(ValueKey('zeuge-$falsch')));
    await _tippe(t, find.text(_de.tagesfall_anklagen(f.personen[falsch].name)));
    expect(find.byKey(const ValueKey('tagesfall-hinweis')), findsOneWidget);
    expect(state.meta.tagesfall('2027-01-10'), isNull);
    // Wer ehrlich ist, lässt sich kein zweites Mal wählen.
    await _tippe(t, find.byKey(ValueKey('zeuge-$falsch')));
    expect(find.text(_de.tagesfall_waehlen), findsOneWidget);

    await _tippe(t, find.byKey(ValueKey('zeuge-${f.loesung}')));
    await _tippe(t, find.text(_de.tagesfall_anklagen(f.personen[f.loesung].name)));
    expect(state.meta.tagesfall('2027-01-10'), (fall: f.id, ergebnis: 1));
    expect(find.text(f.erklaerung), findsOneWidget);
    expect(find.text(_de.tagesfall_mit_hinweis), findsOneWidget);

    await _tippe(t, find.text(_de.tagesfall_teilen));
    expect(geteilt.single.text, allOf(contains(f.text), contains(f.frage), endsWith(_de.tagesfall_teilen_hinweis), isNot(contains(f.erklaerung))));
    await _zu(t);
  });

  testWidgets('Ein verpasster Tag lässt sich nachholen, ein gespielter bleibt offen liegen', (t) async {
    final meta = MetaStore.memory()
      ..name = 'Test'
      ..setzeTagesfall('2027-01-09', 'schach', 2);
    await _oeffne(t, '/tagesfall?tag=2027-01-09', meta: meta);
    await _bis(t, find.byKey(const ValueKey('tagesfall-aufloesung')));
    expect(find.text('Zwei Könige'), findsWidgets);
    final frueher = find.byKey(const ValueKey('tag-2027-01-08'));
    await _tippe(t, frueher);
    await _bis(t, find.text(_de.tagesfall_waehlen));
    expect(find.text(Tagesfall.fuer(_faelle, DateTime(2027, 1, 8)).text), findsOneWidget);
    await _zu(t);
  });

  for (final (breite, schrift) in [(320.0, 2.0), (1280.0, 1.0)]) {
    testWidgets('Kein Überlauf: ${breite.round()} breit, Schrift $schrift', (t) async {
      final meta = MetaStore.memory()
        ..name = 'Test'
        ..setzeTagesfall('2027-01-09', 'schach', 2)
        ..setzeTagesfall('2027-01-10', 'klavier', 1);
      await _oeffne(t, '/tagesfall', breite: breite, schrift: schrift, meta: meta);
      await _bis(t, find.byKey(const ValueKey('tagesfall-aufloesung')));
      expect(find.text(_de.tagesfall_serie(2)), findsOneWidget);
      expect(t.takeException(), isNull);
      await _zu(t);
    });
  }
}
