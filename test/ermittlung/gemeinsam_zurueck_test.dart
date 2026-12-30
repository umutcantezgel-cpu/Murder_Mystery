// Wer beim Verbinden mit einer Runde schon wieder zurückgeht, ist auch wirklich draußen.
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show MethodChannel, rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte/app/einmal.dart';
import 'package:mordakte/ermittlung/gemeinsam/ablage.dart';
import 'package:mordakte/ermittlung/gemeinsam/lobby.dart';
import 'package:mordakte/ermittlung/gemeinsam/runde.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/meta/meta_store.dart' show MetaStore;
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte_netz/io.dart';
import 'package:mordakte_netz/mordakte_netz.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  for (final geht in [true, false]) {
    testWidgets(geht ? 'Beim Verbinden zurück: niemand sitzt heimlich im Raum' : 'Wer wartet, ist in der Runde', (t) async {
      SharedPreferences.setMockInitialValues({});
      // Was der vorige Lauf geladen hat, gehört zu dessen Uhr.
      rootBundle.clear();
      Einmal.vergissAlles();
      t.view.physicalSize = const Size(390, 844);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      HttpOverrides.global = null;
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('mordakte/geraet'), (_) async => null);
      final relais = (await t.runAsync(PhoenixAttrappe.starten))!;
      // Eine langsame Leitung: Sie lässt erst durch, wenn der Test es sagt.
      final frei = Completer<void>(), tor = Uri.parse(relais.url).port;
      final leitung = (await t.runAsync(() => ServerSocket.bind(InternetAddress.loopbackIPv4, 0)))!;
      await t.runAsync(() async => leitung.listen((hin) async {
        await frei.future;
        final weiter = await Socket.connect(InternetAddress.loopbackIPv4, tor);
        unawaited(hin.cast<List<int>>().pipe(weiter).catchError((_) {}));
        unawaited(weiter.cast<List<int>>().pipe(hin).catchError((_) {}));
      }));
      RundenAblage.relayZumPruefen = RelayParameter(url: relais.url.replaceFirst('$tor', '${leitung.port}'), schluessel: relais.schluessel);
      final weg = GoRouter(initialLocation: '/gemeinsam', routes: [
        GoRoute(path: '/gemeinsam', builder: (_, _) => const GemeinsamSeite()),
        GoRoute(path: '/:rest', builder: (_, _) => const Text('Woanders')),
      ]);
      addTearDown(weg.dispose);
      await t.pumpWidget(ChangeNotifierProvider.value(
        value: MetaStore.memory()..name = 'Ben',
        child: MaterialApp.router(theme: buildMordakteTheme(), locale: const Locale('de'), supportedLocales: L.supportedLocales, localizationsDelegates: L.localizationsDelegates, routerConfig: weg),
      ));
      Future<void> warte(bool Function() da) async {
        for (var n = 0; n < 100 && !da(); n++) {
          await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
          await t.pump(const Duration(milliseconds: 50));
        }
      }

      final l = await L.delegate.load(const Locale('de'));
      MKnopf? knopf(String text) => t.widgetList<MKnopf>(find.byType(MKnopf)).where((k) => k.text == text).firstOrNull;
      await warte(() => knopf(l.gemeinsam_oeffnen)?.onPressed != null);
      // In echter Zeit gedrückt, damit die Uhren der Verbindung nicht an der des Tests hängen.
      await t.runAsync(() async {
        knopf(l.gemeinsam_oeffnen)!.onPressed!();
      });
      await t.pump();
      expect(knopf(l.gemeinsam_oeffnen)!.onPressed, isNull, reason: 'Verbindet noch');
      if (geht) {
        await t.tap(find.text(l.common_back));
        await t.pump();
        await t.pump(const Duration(seconds: 1));
        expect(find.text('Woanders'), findsOneWidget);
      }
      var gesehen = false;
      void merke() => gesehen = true;
      Ermittlungsrunde.laufend.addListener(merke);
      addTearDown(() => Ermittlungsrunde.laufend.removeListener(merke));
      frei.complete();
      await warte(() => gesehen);
      expect(gesehen, isTrue, reason: 'Die Verbindung steht');
      await t.pump();
      expect(Ermittlungsrunde.laufend.value, geht ? isNull : isNotNull);
      await t.pumpWidget(const SizedBox.shrink());
      await t.runAsync(() async {
        await Ermittlungsrunde.laufend.value?.verlassen().timeout(const Duration(seconds: 1), onTimeout: () {});
        await leitung.close();
        await relais.schliessen().timeout(const Duration(seconds: 1), onTimeout: () {});
      });
      RundenAblage.relayZumPruefen = null;
    });
  }
}
