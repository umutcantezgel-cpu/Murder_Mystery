import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mordakte/geraet/schnellstart.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/puppenhaus/tage.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte/zeitung/ausgabe.dart';
import 'package:mordakte/zeitung/bote.dart';
import 'package:mordakte/zeitung/stand.dart';
import 'package:mordakte/zeitung/zeitung_seite.dart';
import 'package:provider/provider.dart';

import '../schriften.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await initializeDateFormatting();
    await ladeSchriften();
  });
  setUp(() => Nachtkalender.uhr = () => DateTime(2026, 12, 24, 9));
  tearDown(() => Nachtkalender.uhr = DateTime.now);

  test('Vierzehn Schlagzeilen liegen bereit und stimmen mit der Zeitung überein', () async {
    for (final sprache in ['de', 'en']) {
      final v = await Blattvorrat.laden(sprache), l = lookupL(Locale(sprache));
      final still = Zeitungsbote.angaben(l, v, Zeitungsstand({}), Nachtkalender.heute);
      final ausgaben = (still['ausgaben']! as List).cast<Map<String, Object?>>();
      expect(ausgaben, hasLength(Zeitungsbote.tage));
      expect(still['klopft'], isFalse);
      expect(ausgaben.any((a) => a.containsKey('zeit')), isFalse, reason: 'Ohne Wunsch klopft nichts an');
      for (final a in ausgaben) {
        expect(a['titel'], Ausgabe.vom(DateTime.parse(a['tag']! as String), v).aufmacher.titel);
      }
      final laut = Zeitungsbote.angaben(l, v, Zeitungsstand({'klopft': 19}), Nachtkalender.heute);
      final zeiten = [for (final a in laut['ausgaben']! as List) (a as Map)['zeit'] as int];
      expect(DateTime.fromMillisecondsSinceEpoch(zeiten.first), DateTime(2026, 12, 24, 19));
      expect(DateTime.fromMillisecondsSinceEpoch(zeiten.last), DateTime(2027, 1, 6, 19), reason: 'auch über den Jahreswechsel');
      expect(laut['adresse'], 'mordakte://app/zeitung');
      expect(AppAdresse.ziel(Uri.parse(laut['adresse']! as String)), '/zeitung');
    }
  });

  testWidgets('Auf dem Gerät lässt sich das Anklopfen einstellen', (t) async {
    rootBundle.clear();
    final rufe = <String>[];
    var erlaubt = false;
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(Schnellstart.kanal, (ruf) async {
      rufe.add(ruf.method);
      return ruf.method == 'zeitung_erlaubnis' ? erlaubt : null;
    });
    addTearDown(() => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(Schnellstart.kanal, null));
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final meta = MetaStore.memory();
    Future<void> warte([int n = 14]) async {
      for (var i = 0; i < n; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 8)));
        await t.pump(const Duration(milliseconds: 70));
      }
    }

    await t.pumpWidget(
      ChangeNotifierProvider.value(
        value: meta,
        child: MaterialApp(theme: buildMordakteTheme(), locale: const Locale('de'), localizationsDelegates: L.localizationsDelegates, supportedLocales: L.supportedLocales, home: const ZeitungSeite(zurueck: '/')),
      ),
    );
    await warte();
    Future<void> tippe(String key) async {
      await t.ensureVisible(find.byKey(ValueKey(key)));
      await warte(4);
      await t.tap(find.byKey(ValueKey(key)));
      await warte(6);
    }

    final l = lookupL(const Locale('de'));
    await tippe('klopfen-19');
    expect(meta.zeitung.klopftUm, isNull, reason: 'Das System hat Nein gesagt');
    expect(find.text(l.zeitung_bote_verboten), findsOneWidget);
    erlaubt = true;
    await tippe('klopfen-19');
    expect(meta.zeitung.klopftUm, 19);
    expect(find.text(l.zeitung_bote_verboten), findsNothing);
    await tippe('klopfen-nie');
    expect(meta.zeitung.klopftUm, isNull);
    expect(rufe.where((r) => r == 'zeitung_erlaubnis'), hasLength(2), reason: 'Zum Abschalten braucht es keine Frage');
    expect(find.byKey(const ValueKey('zeitung-anheften')), defaultTargetPlatform == TargetPlatform.android ? findsOneWidget : findsNothing);
    expect(t.takeException(), isNull);
  }, variant: const TargetPlatformVariant({TargetPlatform.android, TargetPlatform.iOS}));
}
