// Bildwerkstatt: ein Kapitel der langen Geschichte in der echten Spielwelt: Stellen aus der Nähe,
// Gespräche und der Grundriss. Keine Behauptungen; nur zum Ansehen. Aufruf:
//   KAPITEL=ravensmoor_01 GERAET=handy flutter test tool/bild/ermittlung_bogen_test.dart  →  build/bild/ermittlung/
// Mit VERHOER=1 spielt es stattdessen das erste Verhör von vorn bis hinten.
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/beweishand.dart';
import 'package:mordakte/ermittlung/gespraech.dart';
import 'package:mordakte/ermittlung/karte.dart';
import 'package:mordakte/ermittlung/seite.dart';
import 'package:mordakte/game/game_view.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/l10n/sprache.dart' as app;
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test/schriften.dart';

const _geraete = {'handy': Size(390, 844), 'pc': Size(1600, 900), 'quer': Size(844, 390), 'fenster': Size(800, 600)};

void main() {
  final geraet = Platform.environment['GERAET']?.split(',');
  final kapitel = Platform.environment['KAPITEL'] ?? 'ravensmoor_01';
  final sprache = Platform.environment['SPRACHE'] ?? 'de';

  setUpAll(() async {
    app.sprache.value = sprache;
    await ladeSchriften();
    final symbole = File('${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
    await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(symbole.readAsBytesSync())))).load();
  });

  for (final MapEntry(key: name, value: groesse) in _geraete.entries) {
    if (!(geraet ?? const ['handy', 'pc']).contains(name)) continue;
    testWidgets(name, (t) async {
      SharedPreferences.setMockInitialValues({});
      t.view.physicalSize = groesse;
      t.view.devicePixelRatio = 1;
      final rahmen = GlobalKey();

      Future<void> warte([int mal = 6]) async {
        for (var i = 0; i < mal; i++) {
          await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
          await t.pump(const Duration(milliseconds: 250));
        }
      }

      Future<void> bild(String seite) async {
        await t.runAsync(() async {
          final b = await (rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage();
          final png = await b.toByteData(format: ui.ImageByteFormat.png);
          File('build/bild/ermittlung/${name}_${kapitel}_$seite.png')
            ..createSync(recursive: true)
            ..writeAsBytesSync(png!.buffer.asUint8List());
          b.dispose();
        });
        for (Object? f = t.takeException(); f != null; f = t.takeException()) {
          debugPrint('$name $seite: $f');
        }
      }

      final tippen = find.byKey(const ValueKey('szene-tippen'));
      Future<void> lies() async {
        for (var i = 0; i < 60 && tippen.evaluate().isNotEmpty; i++) {
          await t.tap(tippen.last, warnIfMissed: false);
          await warte(1);
        }
      }

      await t.pumpWidget(RepaintBoundary(
        key: rahmen,
        child: ChangeNotifierProvider<MetaStore>.value(
          value: MetaStore.memory(),
          child: MaterialApp(debugShowCheckedModeBanner: false, theme: buildMordakteTheme(), locale: Locale(sprache), supportedLocales: L.supportedLocales, localizationsDelegates: L.localizationsDelegates, home: ErmittlungSeite(kapitel: kapitel)),
        ),
      ));
      await warte(12);
      if (Platform.environment['SIEGEL'] != null) {
        await t.tap(find.byKey(const ValueKey('siegel-wahl')));
        await warte(6);
        await bild('titel');
      }
      await lies();
      await warte(24);
      final karte = t.widget<GameView>(find.byType(GameView)).session as ErmittlungsKarte;
      await bild('karte');
      Future<void> hinaus() async {
        await lies();
        for (var i = 0; i < 4 && find.byIcon(Icons.close_rounded).evaluate().isNotEmpty; i++) {
          await t.tap(find.byIcon(Icons.close_rounded).last, warnIfMissed: false);
          await warte(2);
          await lies();
        }
      }

      final k = karte.stand.kapitel;
      if (Platform.environment['VERHOER'] != null) {
        final v = k.verhoere.first, stand = karte.stand;
        for (final f in k.fakten) {
          stand.merke(f.id);
        }
        v.wenn.where((w) => !w.startsWith('!')).forEach(stand.merke);
        await warte(4);
        await lies();
        karte.versetze(stand.personen[v.person]!);
        // Die Funde können erst noch ein Ereignis auslösen.
        for (var i = 0; i < 4 && find.byType(GespraechsFenster).evaluate().isEmpty; i++) {
          karte.onZiel(person: v.person);
          await warte(6);
          await lies();
        }
        await bild('verhoer_vorher');
        await t.tap(find.byIcon(Icons.gavel_rounded).first, warnIfMissed: false);
        await warte(4);
        Future<void> ziehe(int satz, String fakt, [String? name]) async {
          final karte = find.byKey(ValueKey('karte-$fakt'));
          final hand = find.descendant(of: find.byType(Beweishand), matching: find.byType(Scrollable)).first;
          t.state<ScrollableState>(hand).position.jumpTo(0);
          await t.pump();
          await t.scrollUntilVisible(karte, 120, scrollable: hand);
          await warte(1);
          final von = t.getTopLeft(karte) + const Offset(40, 30), nach = t.getCenter(find.byKey(ValueKey('satz-$satz')));
          final zug = await t.startGesture(von);
          for (var i = 1; i <= 12; i++) {
            await zug.moveTo(Offset.lerp(von, nach, i / 12)!);
            await t.pump(const Duration(milliseconds: 25));
          }
          await t.pump(const Duration(milliseconds: 200));
          if (name != null) await bild(name);
          await zug.up();
          await warte(3);
        }

        for (final (r, runde) in v.runden.indexed) {
          await lies();
          await warte(3);
          await bild('verhoer_$r');
          final satz = runde.behauptungen.indexWhere((b) => b.bricht.isNotEmpty);
          final richtig = runde.behauptungen[satz].bricht.firstWhere((f) => stand.weiss(f));
          if (r == 0) {
            await ziehe(satz, stand.notizbuch.firstWhere((f) => !runde.behauptungen[satz].bricht.contains(f.id)).id);
            await bild('verhoer_${r}_daneben');
            await lies();
            await warte(3);
            await bild('verhoer_${r}_danach');
          }
          await ziehe(satz, richtig, 'verhoer_${r}_zug');
          await bild('verhoer_${r}_treffer');
          debugPrint('Runde $r: jetzt ${stand.verhoerStand(v)}, fertig ${stand.weiss('verhoer:${v.id}')}');
        }
        await lies();
        await warte(3);
        await bild('verhoer_ende');
        return;
      }
      var nr = 0;
      for (final s in k.stellen.where((s) => s.wenn.isEmpty && s.handgriffe.any((h) => h.wenn.isEmpty)).take(4)) {
        karte.versetze(s.platz);
        karte.onZiel(stelle: s);
        await warte(8);
        if (nr == 0) await bild('stelle_text');
        await lies();
        await warte(6);
        await bild('stelle_${nr++}');
        await hinaus();
      }
      nr = 0;
      for (final p in karte.stand.personen.keys.take(2).toList()) {
        karte.versetze(karte.stand.personen[p]!);
        karte.onZiel(person: p);
        await warte(2);
        await lies();
        await warte(6);
        await bild('gespraech_$nr');
        // Und was darauf folgt: erst die Frage, dann die Antwort.
        final frage = find.byWidgetPredicate((w) => w.key is ValueKey<String> && (w.key! as ValueKey<String>).value.startsWith('frage-'));
        if (frage.evaluate().isNotEmpty) {
          await t.tap(frage.first, warnIfMissed: false);
          await warte(3);
          await bild('gespraech_${nr}_a');
          await t.tap(tippen.last, warnIfMissed: false);
          await warte(4);
          await bild('gespraech_${nr}_b');
        }
        nr++;
        await hinaus();
      }
      await t.tap(find.byIcon(Icons.map_outlined).first, warnIfMissed: false);
      await warte(4);
      await bild('plan');
    });
  }
}
