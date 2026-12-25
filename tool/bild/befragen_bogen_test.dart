// Bildwerkstatt: die Gespräche einer Akte („Selbst fragen“), Schritt für Schritt.
// ignore_for_file: invalid_use_of_visible_for_testing_member
// Keine Behauptungen. Aufruf: AKTE=ravensmoor NUR=e1_1_zofe flutter test tool/bild/befragen_bogen_test.dart
//   →  build/bild/frage_<stelle>_<nr>.png   (GERAET=quer|pc, BRUCH=1: beim Schweigen einmal zu früh losgelassen)
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/befragen.dart';
import 'package:mordakte/handgriffe/befragen_spiel.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/party/daten.dart';
import 'package:mordakte/party/gespraechsbuehne.dart';
import 'package:mordakte/stil/thema.dart';

import '../../test/party_widgets/hilfe.dart';

final _rahmen = GlobalKey();
final _geraet = Platform.environment['GERAET'] ?? 'hoch';

void main() {
  setUpAll(() async {
    await echteSchriften();
    await echteSymbole();
  });
  final akte = Platform.environment['AKTE'] ?? 'ravensmoor', nur = Platform.environment['NUR'] ?? '';
  testWidgets('Gespräche', (t) async {
    t.view.physicalSize = switch (_geraet) { 'pc' => const Size(1280, 720), 'quer' => const Size(844, 390), _ => const Size(390, 844) };
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final daten = (await t.runAsync(() => PartyDaten.laden(rootBundle, fall: akte)))!;
    Future<void> laufe(double s) async {
      for (var i = 0; i < s * 10; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
    }

    for (final stelle in daten.handarbeit!.stellen) {
      final szene = daten.handarbeit!.roh(stelle).first;
      if (szene['handgriff'] != 'befragen' || !stelle.contains(nur)) continue;
      var nr = 0;
      Future<void> bild() async {
        await t.runAsync(() async {
          for (final e in find.byType(Image).evaluate()) {
            await precacheImage((e.widget as Image).image, e);
          }
        });
        await t.pump(const Duration(milliseconds: 300));
        await t.runAsync(() async {
          final b = await (_rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage();
          final png = await b.toByteData(format: ui.ImageByteFormat.png);
          File('build/bild/frage_${stelle}_${nr++}.png')
            ..createSync(recursive: true)
            ..writeAsBytesSync(png!.buffer.asUint8List());
          b.dispose();
        });
      }

      await t.pumpWidget(
        RepaintBoundary(
          key: _rahmen,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: buildMordakteTheme(akte: AkteStil.fuer(akte)),
            locale: const Locale('de'),
            localizationsDelegates: L.localizationsDelegates,
            supportedLocales: L.supportedLocales,
            home: HandgriffSzene(key: ValueKey(stelle), szene: szene, daten: daten, onFertig: (_) {}, onZurueck: () {}),
          ),
        ),
      );
      final spiel = t.state<BefragenState>(find.byType(Befragen)).spiel;
      while (!spiel.fertig) {
        await laufe(3);
        switch (spiel.jetzt) {
          case Tontreffen(:final antworten):
            await bild();
            await t.tap(find.widgetWithText(Antwortbalken, antworten.reduce((a, b) => a.gut > b.gut ? a : b).text));
          case Gesichtlesen(:final saetze):
            await bild();
            await laufe(26);
            await bild();
            await t.tap(find.widgetWithText(Antwortbalken, saetze.firstWhere((s) => s.falsch).text));
          case Schweigen(:final sekunden):
            await bild();
            if (Platform.environment['BRUCH'] != null) {
              // Zu früh losgelassen: der Satz der Person und was zu tun ist.
              final zuFrueh = await t.startGesture(t.getCenter(find.byKey(const Key('befragen-halten'))));
              await laufe(2);
              await zuFrueh.up();
              await laufe(1);
              await bild();
            }
            final g = await t.startGesture(t.getCenter(find.byKey(const Key('befragen-halten'))));
            await laufe(sekunden * 0.55);
            await bild();
            await laufe(sekunden * 0.6);
            await g.up();
          case null:
        }
        await laufe(4);
        await bild();
        await t.tap(find.byKey(const Key('befragen-weiter')));
      }
      await laufe(3);
      await bild();
    }
    await t.pumpWidget(const SizedBox());
  });
}
