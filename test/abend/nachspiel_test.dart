// Vier Wahrheiten: Zu jedem möglichen Täter gehört ein Nachspiel, es öffnet sich nur nach einer
// richtigen Anklage, und ein neuer Abend bringt bevorzugt einen Täter, den das Gerät noch nicht hatte.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/abend/nachspiel.dart';
import 'package:mordakte/abend/nachspiel_blatt.dart';
import 'package:mordakte/karten/katalog_laden.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte_core/mordakte_core.dart' show FallCode;
import 'package:mordakte_core/runden.dart' show AbendErgebnis;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Map<String, Object?> _json(String pfad) => jsonDecode(File(pfad).readAsStringSync()) as Map<String, Object?>;

final _akten = [for (final a in _json('content/party/akten.json')['akten'] as List) (a as Map)['id'] as String];
List<String> _pfade(String akte) => (_json('content/party/$akte/fall.json')['pfade'] as List).cast<String>();

AbendErgebnis _abend(String pfad, {required bool richtig}) => AbendErgebnis(
      akte: 'schlosskeller',
      salz: 'salz-$pfad',
      spielerId: 'me',
      rolle: 'klasse:forensic',
      pfad: pfad,
      anklageRichtig: richtig,
      ende: richtig ? 'ende_meister' : 'ende_falsch',
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  for (final akte in _akten) {
    test('$akte: ein Nachspiel je möglichem Täter', () async {
      final n = await Nachspiel.laden(akte);
      expect(n.keys, unorderedEquals(_pfade(akte)));
      for (final b in n.values) {
        expect(b.zeilen, hasLength(3), reason: b.pfad);
        expect([b.datum, b.titel, b.satz, ...b.zeilen].where((t) => t.trim().isEmpty), isEmpty, reason: b.pfad);
        // Vorlesbar: Ziffern nur in der Kopfzeile.
        expect([b.titel, b.satz, ...b.zeilen].where((t) => t.contains(RegExp(r'\d'))), isEmpty, reason: b.pfad);
      }
    });
  }

  test('Der Stand merkt gelöste und entwischte Täter und überlebt einen Neustart', () async {
    final meta = await MetaStore.load();
    final katalog = await kartenBereit(meta);
    meta.verbucheAbend(abendId: 'a', ergebnis: _abend('fatma', richtig: false), katalog: katalog);
    meta.verbucheAbend(abendId: 'b', ergebnis: _abend('olli', richtig: true), katalog: katalog);
    meta.verbucheAbend(abendId: 'c', ergebnis: _abend('olli', richtig: true), katalog: katalog);
    for (final m in [meta, await MetaStore.load()]) {
      expect(m.akten['schlosskeller']!.gesehen, ['fatma', 'olli']);
      expect(m.akten['schlosskeller']!.wahrheiten, ['olli']);
    }
  });

  test('Zufall bevorzugt neue Täter, schließt aber keinen aus', () {
    final pfade = _pfade('schlosskeller');
    const stand = AkteStand(gesehen: ['ahmet', 'fatma', 'olli'], wahrheiten: ['ahmet', 'fatma']);
    final zufall = Random(5);
    final zahl = {for (final p in pfade) p: 0};
    for (var i = 0; i < 800; i++) {
      final p = FallCode.lesen(neuerFallCode(stand, pfade, zufall: zufall))!.pfad(pfade);
      zahl[p] = zahl[p]! + 1;
    }
    // Gewichte 1, 1, 2, 4 von 8.
    expect(zahl['can'], inInclusiveRange(340, 460));
    expect(zahl['olli'], inInclusiveRange(150, 250));
    expect(zahl['ahmet'], inInclusiveRange(60, 140));
    expect(zahl['fatma'], inInclusiveRange(60, 140));
    expect(FallCode.lesen(neuerFallCode(const AkteStand(), const ['merle'], zufall: zufall)), isNotNull);
  });

  Future<void> zeige(WidgetTester tester, Widget kind, MetaStore meta, {double schrift = 1}) async {
    tester.view.physicalSize = const Size(320, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      await tester.pumpWidget(
        ChangeNotifierProvider<MetaStore>.value(
          value: meta,
          child: MaterialApp(
            locale: const Locale('de'),
            localizationsDelegates: L.localizationsDelegates,
            supportedLocales: L.supportedLocales,
            builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(schrift)), child: child!),
            home: AkteThema(akte: 'schlosskeller', child: Scaffold(body: SingleChildScrollView(child: kind))),
          ),
        ),
      );
      for (var i = 0; i < 50 && find.textContaining('von 4').evaluate().isEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
        await tester.pump();
      }
    });
    await tester.pumpAndSettle();
  }

  for (final schrift in [1.0, 2.0]) {
    testWidgets('Umschläge der Akte: ein Tipp auf den offenen legt das Nachspiel hin (Schrift $schrift)', (tester) async {
      final meta = MetaStore.memory();
      await tester.runAsync(() async {
        final katalog = await kartenBereit(meta);
        meta.verbucheAbend(abendId: 'a', ergebnis: _abend('fatma', richtig: true), katalog: katalog);
        meta.verbucheAbend(abendId: 'b', ergebnis: _abend('ahmet', richtig: false), katalog: katalog);
      });
      await zeige(tester, const WahrheitenBlatt(akte: 'schlosskeller', siegel: 'SK'), meta, schrift: schrift);
      expect(find.text('Vier Wahrheiten'), findsOneWidget);
      expect(find.text('1 von 4 gelöst'), findsOneWidget);
      expect(find.text('Fatma'), findsOneWidget);
      expect(find.text('Entwischt'), findsOneWidget);
      expect(find.text('Versiegelt'), findsNWidgets(2));
      // Wer entwischt ist oder noch fehlt, bleibt ungenannt.
      for (final name in ['Ahmet', 'Olli', 'Can']) {
        expect(find.textContaining(name), findsNothing);
      }
      expect(find.byType(NachspielBlatt), findsNothing);
      await tester.tap(find.byKey(const ValueKey('wahrheit-fatma')));
      await tester.pumpAndSettle();
      expect(find.text('Bitte fragen Sie. Wir haben Stifte.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Ende des Abends: falsche Anklage lässt den Umschlag zu, richtige öffnet ihn', (tester) async {
    for (final richtig in [false, true]) {
      final meta = MetaStore.memory();
      final e = _abend('olli', richtig: richtig);
      await tester.runAsync(() async => meta.verbucheAbend(abendId: 'a', ergebnis: e, katalog: await kartenBereit(meta)));
      await zeige(tester, AbendNachspiel(key: ValueKey(richtig), ergebnis: e), meta);
      expect(find.byType(NachspielBlatt), richtig ? findsOneWidget : findsNothing);
      expect(find.text('Bleibt zu, bis die Anklage stimmt'), richtig ? findsNothing : findsOneWidget);
      expect(find.text('${richtig ? 1 : 0} von 4 gelöst'), findsOneWidget);
    }
  });
}
