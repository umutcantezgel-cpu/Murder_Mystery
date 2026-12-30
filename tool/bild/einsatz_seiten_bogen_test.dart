// Bildwerkstatt: Auswahl, Auftrag und Ergebnis der Nachteinsätze.
// Aufruf: GERAET=hoch|quer|pc flutter test tool/bild/einsatz_seiten_bogen_test.dart  →  build/bild/nacht_*.png
// EINSATZ=zartbitter_1 zeigt den Auftrag einer anderen Nacht.
// Ein Gerät je Aufruf: Geladene Texte überleben den Wechsel der Testuhr nicht.
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show debugDefaultTargetPlatformOverride;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte/einsatz/einsatz_seite.dart';
import 'package:mordakte/einsatz/uebersicht.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/stil/widgets/m_knopf.dart';
import 'package:mordakte/stil/thema.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test/party_widgets/hilfe.dart';

const _geraete = {'hoch': Size(390, 844), 'quer': Size(844, 390), 'pc': Size(1440, 810)};

void main() {
  setUpAll(() async {
    await echteSchriften();
    final symbole = File('${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
    if (symbole.existsSync()) await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(symbole.readAsBytesSync())))).load();
  });

  for (final g in _geraete.entries) {
    if (!(Platform.environment['GERAET'] ?? 'hoch').split(',').contains(g.key)) continue;
    testWidgets('Nachteinsätze ${g.key}', (t) async {
      if (g.key == 'pc') debugDefaultTargetPlatformOverride = TargetPlatform.linux;
      t.view.physicalSize = g.value;
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      SharedPreferences.setMockInitialValues({});
      final meta = (await t.runAsync(MetaStore.load))!;
      meta
        ..bucheEinsatz('ravensmoor_1', sterne: 7, sekunden: 143, gesehen: false)
        ..bucheEinsatz('ravensmoor_2', sterne: 2, sekunden: 251, gesehen: true)
        ..bucheEinsatz('blue_palm_1', sterne: 5, sekunden: 260, gesehen: false);
      final rahmen = GlobalKey();
      final wege = GoRouter(
        initialLocation: '/einsaetze',
        routes: [
          GoRoute(path: '/einsaetze', builder: (_, _) => const EinsaetzeSeite()),
          GoRoute(path: '/einsatz/:id', builder: (_, s) => EinsatzSeite(key: ValueKey(s.pathParameters['id']), id: s.pathParameters['id']!)),
        ],
      );
      await t.pumpWidget(
        RepaintBoundary(
          key: rahmen,
          child: ChangeNotifierProvider.value(
            value: meta,
            child: MaterialApp.router(
              debugShowCheckedModeBanner: false,
              locale: const Locale('de'),
              localizationsDelegates: L.localizationsDelegates,
              supportedLocales: L.supportedLocales,
              theme: buildMordakteTheme(),
              routerConfig: wege,
            ),
          ),
        ),
      );
      Future<void> warte() async {
        for (var i = 0; i < 12; i++) {
          await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
          await t.pump(const Duration(milliseconds: 100));
        }
      }

      Future<void> bild(String name) async {
        await t.runAsync(() async {
          for (final e in find.byType(Image).evaluate()) {
            await precacheImage((e.widget as Image).image, e);
          }
        });
        await t.pump(const Duration(milliseconds: 300));
        await t.runAsync(() async {
          final b = await (rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: g.key == 'pc' ? 1 : 2);
          final png = await b.toByteData(format: ui.ImageByteFormat.png);
          Directory('build/bild').createSync(recursive: true);
          File('build/bild/nacht_${g.key}_$name.png').writeAsBytesSync(png!.buffer.asUint8List());
          b.dispose();
        });
      }

      await warte();
      await bild('1_auswahl');
      t.state<ScrollableState>(find.byType(Scrollable).first).position.jumpTo(99999);
      await warte();
      await bild('1_unten');
      wege.push('/einsatz/${Platform.environment['EINSATZ'] ?? 'ravensmoor_3'}');
      await warte();
      await bild('2_auftrag');

      // Die zweite Nacht: Meldung, Entscheidung, Folge, Ergebnis, erwischt.
      wege.pushReplacement('/einsatz/ravensmoor_2');
      await warte();
      Future<void> tippe(String text) async {
        await t.tap(find.text(text).hitTestable().first);
        await warte();
      }

      await tippe('Hineinschleichen');
      EinsatzSpielState spiel() => t.state<EinsatzSpielState>(find.byType(EinsatzSpiel));
      for (final id in ['speiseplan', 'samen', 'wachbuch', 'vergleich']) {
        final karte = spiel().karte;
        karte.erledige(karte.aufgaben.firstWhere((a) => a.id == id));
        await warte();
        if (id == 'speiseplan') await bild('3_meldung');
        await tippe('Weiter');
      }
      await bild('4_entscheidung');
      await t.tap(find.byType(MKnopf).hitTestable().first);
      await warte();
      await bild('5_folge');
      await tippe('Weiter');
      spiel().karte.onErwischt?.call();
      await warte();
      await bild('6_erwischt');
      await t.tap(find.byType(MKnopf).hitTestable().first);
      await warte();
      final karte = spiel().karte;
      karte.onEnde?.call(karte.ergebnis);
      await warte();
      await bild('7_ergebnis');
      await t.pumpWidget(const SizedBox());
      debugDefaultTargetPlatformOverride = null;
    });
  }
}
