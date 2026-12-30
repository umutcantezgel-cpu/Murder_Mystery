// Bildwerkstatt: „Vier Hände“ im echten Kapitel, allein mit jemandem aus dem Kapitel, dazu die Sammlung der Randnotizen.
// Keine Behauptungen; nur zum Ansehen.
// Aufruf: flutter test --no-pub tool/bild/vierhaendig_test.dart   →  build/bild/vh_<kapitel>_<was>[_pc][_quer][_en].png
//   KAPITEL=geschichte_10,sendeschluss_02 (oder `sammlung`), GERAET=pc, KLEIN=1, QUER=1, SPRACHE=en.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/karte.dart';
import 'package:mordakte/ermittlung/kapitel.dart' show Platz;
import 'package:mordakte/ermittlung/seite.dart';
import 'package:mordakte/game/game_view.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/l10n/sprache.dart';
import 'package:mordakte/meta/meta_store.dart' show MetaStore;
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte/vierhaendig/fenster.dart';
import 'package:mordakte/vierhaendig/sammlung.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test/party_widgets/hilfe.dart';
import '../../test/rueckwaerts/mitspieler.dart';

final _umgebung = Platform.environment;
final _pc = _umgebung['GERAET'] == 'pc', _klein = _umgebung['KLEIN'] == '1', _quer = _umgebung['QUER'] == '1', _spr = _umgebung['SPRACHE'] ?? 'de';

void main() {
  setUpAll(echteSchriften);

  for (final was in (_umgebung['KAPITEL'] ?? 'geschichte_10,sendeschluss_02,sammlung').split(',')) {
    testWidgets(was, variant: TargetPlatformVariant.only(_pc ? TargetPlatform.windows : TargetPlatform.android), (t) async {
      // ignore: invalid_use_of_visible_for_testing_member
      SharedPreferences.setMockInitialValues({});
      sprache.value = _spr;
      final g = _pc ? (_klein ? const Size(1280, 720) : const Size(1440, 900)) : (_klein ? const Size(360, 640) : const Size(390, 844));
      t.view.physicalSize = _quer ? g.flipped : g;
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final rahmen = GlobalKey();

      Future<void> warte([int mal = 6]) async {
        for (var i = 0; i < mal; i++) {
          await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
          await t.pump(const Duration(milliseconds: 250));
        }
      }

      Future<void> bild(String seite) async {
        await t.runAsync(() async {
          final b = await (rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage();
          File('build/bild/vh_${was}_$seite${_pc ? '_pc' : ''}${_quer ? '_quer' : ''}${_spr == 'de' ? '' : '_$_spr'}.png')
            ..createSync(recursive: true)
            ..writeAsBytesSync((await b.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());
          b.dispose();
        });
        for (Object? f = t.takeException(); f != null; f = t.takeException()) {
          debugPrint('$was $seite: $f');
        }
      }

      Future<void> auf(MetaStore meta, Widget seite) => t.pumpWidget(RepaintBoundary(
            key: rahmen,
            child: ChangeNotifierProvider<MetaStore>.value(
              value: meta,
              child: MaterialApp(debugShowCheckedModeBanner: false, theme: buildMordakteTheme(), locale: Locale(_spr), supportedLocales: L.supportedLocales, localizationsDelegates: L.localizationsDelegates, home: seite),
            ),
          ));

      if (was == 'sammlung') {
        final meta = MetaStore.memory();
        await auf(meta, const RandnotizenSeite());
        await warte();
        await bild('leer');
        for (final k in ['geschichte_01', 'geschichte_09', 'geschichte_10', 'schlosskeller_01', 'schlosskeller_02', 'schlosskeller_04', 'sendeschluss_01', 'sendeschluss_02', 'sendeschluss_03']) {
          meta.haende.finde(k, k.startsWith('geschichte') ? 1 : null);
        }
        for (final reihe in ['geschichte', 'schlosskeller', 'sendeschluss']) {
          await auf(meta, RandnotizenSeite(key: ValueKey(reihe), reihe: reihe));
          await warte();
          await bild(reihe);
        }
        return;
      }

      await auf(MetaStore.memory(), ErmittlungSeite(kapitel: was));
      await warte(12);
      final tippen = find.byKey(const ValueKey('szene-tippen'));
      for (var i = 0; i < 60 && tippen.evaluate().isNotEmpty; i++) {
        await t.tap(tippen.last, warnIfMissed: false);
        await warte(1);
      }
      await warte(16);
      final karte = t.widget<GameView>(find.byType(GameView)).session as ErmittlungsKarte;
      for (var i = 0; i < ErmittlungsKarte.haendeAb; i++) {
        karte.stand.merke('m_probe_$i');
      }
      final (x, y) = karte.haendeKachel!;
      karte.versetze(Platz.kachel(x + 0.5, y + 1.2));
      await warte(10);
      await bild('karte');
      karte.onHaende!();
      await warte();
      await bild('zettel');
      await t.tap(find.byKey(const ValueKey('haende-los')));
      await warte();
      await bild('rolle');
      await t.tap(find.byKey(const ValueKey('haende-bereit')));
      await warte(3);
      final v = t.widget<Haendefenster>(find.byType(Haendefenster)).v;
      await bild('spiel');
      if (v.schicht case final s?) {
        final denker = Mitdenker(s);
        for (var i = 0; i < 6000 && v.schicht != null; i++) {
          denker.vergeht(1 / 30);
          await t.pump(const Duration(milliseconds: 33));
          if (i == 200) await bild('spiel_spaeter');
        }
      }
      await warte(12);
      await bild('seite');
      if (find.byKey(const ValueKey('haende-wort-1')).evaluate().isNotEmpty) {
        await t.ensureVisible(find.byKey(const ValueKey('haende-wort-1')));
        await warte(2);
        await bild('frage');
        await t.tap(find.byKey(const ValueKey('haende-wort-1')));
        await warte(10);
        await bild('antwort');
      }
      await t.tap(find.byKey(const ValueKey('haende-zu')));
      await warte();
      await bild('danach');
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 20));
    });
  }
}
