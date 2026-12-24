// Plattenkiste im Profil: Nur gespielte Akten und erreichte Enden bringen ihre
// Platte mit, der Rest bleibt eine einzige namenlose Hülle. Auflegen und
// Herunternehmen stellt die Musik der Detektei.
// Mit BILD=1 schreibt der Test die Kiste nach build/bild/plattenkiste_<breite>.png.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/klang/plattenkiste.dart';
import 'package:mordakte/klang/regie.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/meta/meta_store.dart' show AkteStand;
import 'package:mordakte_klang/mordakte_klang.dart' show liedSprachen, liederMitWorten, musikDatei;

import '../party_widgets/hilfe.dart' show echteSchriften;

void main() {
  setUpAll(echteSchriften);
  tearDown(() => Musikregie.instanz.platte.value = null);

  Future<void> zeige(WidgetTester t, Map<String, AkteStand> akten, {double breite = 390, Set<String> kapitel = const {}}) async {
    t.view.physicalSize = Size(breite, 900);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      locale: const Locale('de'),
      localizationsDelegates: L.localizationsDelegates,
      supportedLocales: L.supportedLocales,
      home: Scaffold(
        body: RepaintBoundary(
          key: const ValueKey('bild'),
          child: SingleChildScrollView(padding: const EdgeInsets.all(16), child: Plattenkiste(akten: akten, fertig: kapitel.contains)),
        ),
      ),
    ));
    await t.pump(const Duration(milliseconds: 600));
  }

  testWidgets('Anfangs liegt nur die Titelmusik da, der Rest bleibt namenlos', (t) async {
    await zeige(t, const {});
    expect(find.text('Nach Mitternacht'), findsOneWidget);
    expect(find.text('Noch verschlossen'), findsOneWidget);
    for (final p in platten.skip(1)) {
      expect(find.text(p.titel), findsNothing, reason: p.musik);
    }
  });

  testWidgets('Zu Ende gespielte Kapitel bringen Platten mit, auf Handys ohne die großen Stücke', (t) async {
    const kapitel = {'geschichte_01', 'blue_palm_09'};
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    await zeige(t, const {}, kapitel: kapitel);
    expect(find.text('Die andere Hälfte'), findsOneWidget);
    expect(find.text('Frag mich nicht'), findsOneWidget);
    expect(find.text('Wir schneiden nur'), findsNothing);
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    await zeige(t, const {'schlosskeller': AkteStand(gespielt: 1)}, kapitel: kapitel);
    expect(find.text('Die andere Hälfte'), findsOneWidget);
    expect(find.text('Frag mich nicht'), findsNothing);
    debugDefaultTargetPlatformOverride = null;
  });

  test('Jede Platte hat ihre Musik', () {
    bool da(String name) => File('assets/klang/${musikDatei('musik_$name')}').existsSync();
    for (final p in platten) {
      expect(liederMitWorten.contains(p.musik) ? liedSprachen.every((s) => da('${p.musik}_$s')) : da(p.musik), isTrue, reason: p.musik);
      expect(da(p.rueckmusik), p.rueckseite != null, reason: p.musik);
      expect(da(p.zugabemusik), p.zugabe != null, reason: p.musik);
    }
    expect(platten.map((p) => p.akte).nonNulls.toSet(), akteKlang.keys.toSet());
  });

  for (final breite in [320.0, 390.0, 1000.0]) {
    testWidgets('Auflegen und herunternehmen, $breite px', (t) async {
      await zeige(t, const {
        'schlosskeller': AkteStand(gespielt: 1, enden: ['ende_meister']),
        'ravensmoor': AkteStand(gespielt: 2, enden: ['ende_teilerfolg']),
      }, breite: breite);
      expect(find.text('Der Regen lässt nach'), findsOneWidget);
      expect(find.text('Zu spät'), findsNothing);
      await t.tap(find.text('Die Standuhr'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 500));
      expect(Musikregie.instanz.platte.value, 'ravensmoor');
      expect(Musikregie.instanz.bild.musik, 'ravensmoor');
      expect(Musikregie.instanz.bild.atmosphaere, klangDetektei.atmosphaere);
      if (Platform.environment['BILD'] == '1') {
        await t.runAsync(() async {
          final b = await t.renderObject<RenderRepaintBoundary>(find.byKey(const ValueKey('bild'))).toImage();
          final png = await b.toByteData(format: ui.ImageByteFormat.png);
          File('build/bild/plattenkiste_${breite.toInt()}.png')
            ..createSync(recursive: true)
            ..writeAsBytesSync(png!.buffer.asUint8List());
        });
      }
      // Noch ein Tipp dreht sie um, der dritte bringt die Zugabe, der vierte
      // nimmt sie herunter.
      await t.tap(find.text('Die Standuhr'));
      await t.pump();
      expect(Musikregie.instanz.bild.musik, 'ravensmoor_ruhig');
      await t.tap(find.text('Das Haus schläft'));
      await t.pump();
      expect(Musikregie.instanz.bild.musik, 'ravensmoor_spur');
      await t.tap(find.text('Neun kalte Zimmer'));
      await t.pump();
      expect(Musikregie.instanz.bild, klangDetektei);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox.shrink());
    });
  }
}
