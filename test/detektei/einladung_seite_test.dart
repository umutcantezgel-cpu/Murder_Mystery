// Einladungskarte: In jeder Akte und beiden Sprachen passt der Text in voller Größe auf die Karte.
// Was jemand einträgt, steht auf der Karte, in der Nachricht und bleibt auf dem Gerät.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/app/app.dart';
import 'package:mordakte/app/app_state.dart';
import 'package:mordakte/detektei/akten.dart';
import 'package:mordakte/detektei/einladung_seite.dart';
import 'package:mordakte/detektei/gastgeber_seite.dart';
import 'package:mordakte/l10n/gen/app_localizations_de.dart';
import 'package:mordakte/l10n/gen/app_localizations_en.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/party/teilen.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _de = LDe();

/// Die Schriften der Karte, damit die Breiten stimmen (sonst misst der Test die Kästchenschrift).
Future<void> _schriften() async {
  final manifest = (jsonDecode(await rootBundle.loadString('FontManifest.json')) as List).cast<Map>();
  for (final f in manifest) {
    final lader = FontLoader(f['family'] as String);
    for (final d in (f['fonts'] as List).cast<Map>()) {
      lader.addFont(rootBundle.load(d['asset'] as String));
    }
    await lader.load();
  }
}

Future<AppState> _oeffne(WidgetTester t, String ort, {double breite = 390, double schrift = 1}) async {
  t.view.physicalSize = Size(breite, 844);
  t.view.devicePixelRatio = 1;
  t.platformDispatcher.textScaleFactorTestValue = schrift;
  addTearDown(t.view.reset);
  addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
  final state = AppState(meta: MetaStore.memory()..name = 'Test', scenarios: const {});
  await t.runAsync(() async {
    await AktenKatalog.laden();
    await Gastgeberzettel.laden('nachtexpress');
    await t.pumpWidget(MordakteApp(app: state, initialLocation: ort));
  });
  return state;
}

Future<void> _bis(WidgetTester t, Finder f) async {
  for (var i = 0; i < 200 && f.evaluate().isEmpty; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 25)));
    await t.pump(const Duration(milliseconds: 30));
  }
  await t.pump(const Duration(milliseconds: 400));
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  tearDown(() => teilenUeber = (p) => SharePlus.instance.share(p));

  testWidgets('In jeder Akte passt die volle Karte, auf Deutsch und Englisch', (t) async {
    await t.runAsync(_schriften);
    final akten = (await t.runAsync(AktenKatalog.laden))!;
    expect(akten, hasLength(10));
    for (final akte in akten) {
      final z = Gastgeberzettel.ausJson(jsonDecode(File('content/party/zusatz/${akte.id}/gastgeber.json').readAsStringSync()) as Map<String, Object?>);
      final tafel = (jsonDecode(File('content/sprachen/en/${akte.id}.json').readAsStringSync()) as Map)['texte'] as Map;
      final e = z.einladung!;
      for (final (l, text, kleidung) in [
        (_de, e, z.teile['kleidung']!.first.name),
        (LEn(), (art: tafel[e.art] as String, text: tafel[e.text] as String, schluss: tafel[e.schluss] as String), tafel[z.teile['kleidung']!.first.name] as String),
      ]) {
        await t.pumpWidget(MaterialApp(
          home: Center(
            child: EinladungsKarte(l: l, akte: akte, text: text, daten: (wann: 'Samstag, 16. Januar, 19 Uhr', wo: 'Bei Lena', kleidung: kleidung, dazu: 'Bring Hunger mit!')),
          ),
        ));
        expect(t.takeException(), isNull, reason: '${akte.id} ${l.localeName}');
        final block = find.byKey(const ValueKey('einladung-text'));
        final platz = t.getSize(find.ancestor(of: block, matching: find.byType(FittedBox)).first);
        // Lange Texte werden kleiner, aber nie unter 13 Punkt (17 × 0,77).
        expect(platz.height / t.getSize(block).height, greaterThan(0.77), reason: '${akte.id} ${l.localeName}: Der Text wird zu klein');
      }
    }
  });

  testWidgets('Eintragen, als Nachricht teilen, wiederkommen', (t) async {
    final geteilt = <ShareParams>[];
    teilenUeber = (p) async {
      geteilt.add(p);
      return const ShareResult('ok', ShareResultStatus.success);
    };
    final state = await _oeffne(t, '/akte/nachtexpress/einladung');
    final wann = find.byKey(const ValueKey('einladung-wann'));
    await _bis(t, wann);
    await t.ensureVisible(wann);
    await t.enterText(wann, 'Freitag, 20 Uhr');
    await t.enterText(find.byKey(const ValueKey('einladung-wo')), 'Bei Kim');
    await t.pump();
    expect(find.descendant(of: find.byType(EinladungsKarte), matching: find.text('Freitag, 20 Uhr')), findsOneWidget);
    expect(state.meta.einladung('nachtexpress'), {'wann': 'Freitag, 20 Uhr', 'wo': 'Bei Kim', 'kleidung': 'Reisen mit Stil', 'dazu': ''});

    final knopf = find.text(_de.gastkarte_nachricht);
    await t.ensureVisible(knopf);
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(knopf);
    await t.pump();
    expect(geteilt.single.subject, 'Einladung: Nachtexpress 1931');
    expect(geteilt.single.text, startsWith('Fahrkarte: Nachtexpress 1931\n'));
    expect(geteilt.single.text, contains('Wann: Freitag, 20 Uhr\nWo: Bei Kim\nKleidung: Reisen mit Stil\n'));
    expect(geteilt.single.text, isNot(contains('null')));
    await t.pumpWidget(const SizedBox.shrink());
    await t.pump(const Duration(seconds: 1));
  });

  testWidgets('Die Karte wird ein Bild in dreifacher Größe', (t) async {
    late BuildContext da;
    await t.pumpWidget(MaterialApp(home: Builder(builder: (c) => SizedBox.expand(key: ValueKey(da = c)))));
    final akte = (await t.runAsync(AktenKatalog.laden))!.last;
    const text = (art: 'Telegramm', text: 'Grab gefunden.', schluss: 'Komm schnell!');
    final png = await t.runAsync<Uint8List?>(
      () => widgetAlsPng(da, EinladungsKarte(l: _de, akte: akte, text: text, daten: (wann: '', wo: '', kleidung: '', dazu: '')), groesse: EinladungsKarte.groesse),
    );
    final bild = (await t.runAsync(() => decodeImageFromList(png!)))!;
    expect((bild.width, bild.height), (1170, 1680));
  });

  for (final (breite, schrift) in [(320.0, 2.0), (1280.0, 1.0)]) {
    testWidgets('Kein Überlauf: ${breite.round()} breit, Schrift $schrift', (t) async {
      await _oeffne(t, '/akte/nachtexpress/einladung', breite: breite, schrift: schrift);
      await _bis(t, find.byKey(const ValueKey('einladung-dazu')));
      expect(find.byType(EinladungsKarte), findsOneWidget);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox.shrink());
      await t.pump(const Duration(seconds: 1));
    });
  }
}
