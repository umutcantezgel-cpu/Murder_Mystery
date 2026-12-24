// Bildwerkstatt: „Dein Büro“ auf seiner echten Seite, auf Handy und PC. Keine Behauptungen; nur zum Ansehen.
//   GERAET=hoch,quer,pc SPRACHE=en NUR=karte,abend,besuch,sitzen,ansehen,platten,himmel,buch,einrichten,wahl flutter test --no-pub tool/bild/buero_bogen_test.dart
//   →  build/bild/buero/. KAPITEL=30 bestimmt, wie viele Kapitel gelöst sind, STAND='{…}' den eingerichteten Stand,
//   STUNDE=9 die Uhrzeit, BESUCH=<id> wer klopft, BESUCHE=7 wie viele schon da waren,
//   MOEBEL=<id> worauf man sitzt, DAZU=raetselschrank,tuba was außerdem im Vorzimmer steht (mit NUR=einrichten).
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show debugDefaultTargetPlatformOverride;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte/buero/besuch.dart';
import 'package:mordakte/buero/einrichten.dart';
import 'package:mordakte/buero/seite.dart';
import 'package:mordakte/buero/stand.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/l10n/sprache.dart' as app;
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test/party_widgets/hilfe.dart';

const _geraete = {'hoch': Size(390, 844), 'quer': Size(844, 390), 'pc': Size(1600, 900)};

void main() {
  final env = Platform.environment;
  final geraet = env['GERAET']?.split(',') ?? const ['hoch', 'pc'], nur = env['NUR']?.split(','), sprache = env['SPRACHE'] ?? 'de';

  setUpAll(() async {
    app.sprache.value = sprache;
    await echteSchriften();
    final symbole = File('${env['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
    await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(symbole.readAsBytesSync())))).load();
  });

  for (final MapEntry(key: name, value: groesse) in _geraete.entries) {
    if (!geraet.contains(name)) continue;
    for (final was in const ['karte', 'abend', 'besuch', 'sitzen', 'ansehen', 'platten', 'himmel', 'buch', 'einrichten', 'wahl']) {
      if (nur != null && !nur.contains(was)) continue;
      testWidgets('$name $was', (t) async {
        if (name == 'pc') debugDefaultTargetPlatformOverride = TargetPlatform.linux;
        t.view.physicalSize = groesse * 2;
        t.view.devicePixelRatio = 2;
        addTearDown(t.view.reset);
        SharedPreferences.setMockInitialValues({});
        final meta = (await t.runAsync(MetaStore.load))!;
        final kapitel = (jsonDecode(File('content/ermittlung/index.json').readAsStringSync()) as Map)['kapitel'] as List;
        for (final k in kapitel.take(int.parse(env['KAPITEL'] ?? '30'))) {
          meta.schliesseErmittlung(k as String, sterne: 3, minuten: 40);
        }
        if (env['STAND'] case final s?) meta.sichereBuero((jsonDecode(s) as Map).cast());
        final stunde = was == 'abend' ? 22 : int.parse(env['STUNDE'] ?? '11');
        final rahmen = GlobalKey();
        rootBundle.clear();
        await t.pumpWidget(
          RepaintBoundary(
            key: rahmen,
            child: ChangeNotifierProvider.value(
              value: meta,
              child: MaterialApp.router(
                debugShowCheckedModeBanner: false,
                locale: Locale(sprache),
                localizationsDelegates: L.localizationsDelegates,
                supportedLocales: L.supportedLocales,
                theme: buildMordakteTheme(),
                routerConfig: GoRouter(initialLocation: '/', routes: [GoRoute(path: '/', builder: (_, _) => BueroSeite(jetzt: DateTime(2026, 12, 24, stunde)))]),
              ),
            ),
          ),
        );
        Future<void> warte(int n) async {
          for (var i = 0; i < n; i++) {
            await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
            await t.pump(const Duration(milliseconds: 60));
          }
        }

        final BueroSeiteState seite = t.state(find.byType(BueroSeite));
        for (var i = 0; i < 100 && seite.karte == null; i++) {
          await warte(1);
        }
        await warte(20);
        for (final id in env['DAZU']?.split(',') ?? const <String>[]) {
          final b = seite.leben!.buero, m = b.katalog[id]!;
          final (x, y) = b.plan.platzFuer(m, b.steht, x: 14, y: 4)!;
          b.stelle(m, x, y);
          await warte(4);
        }
        switch (was) {
          case 'besuch':
            if (env['BESUCH'] case final id?) seite.leben!.buch.besuche.retainWhere((b) => b.id == id);
            await t.pump(const Duration(seconds: 8));
            await warte(40);
          case 'sitzen':
            seite.karte!.setzeDich(seite.leben!.buero.steht.firstWhere((s) => s.moebel.id == (env['MOEBEL'] ?? 'dein_stuhl')));
          case 'ansehen':
            seite.karte!.onStueck(seite.leben!.buero.steht.firstWhere((s) => s.moebel.tut == 'fallwand' || s.moebel.tut == 'weiter'));
          case 'himmel':
            seite.karte!.onStueck(Stueck(seite.leben!.buero.katalog['fernrohr']!, 0, 0));
          case 'platten':
            seite.auf(Bueroblatt.platten);
          case 'buch':
            for (final Besuch b in seite.leben!.buch.besuche.take(int.parse(env['BESUCHE'] ?? '7'))) {
              seite.leben!.buero.war(b.id, 0);
            }
            seite.auf(Bueroblatt.buch);
          case 'einrichten' || 'wahl':
            seite.auf(Bueroblatt.einrichten);
            await warte(10);
            if (was == 'wahl') {
              final b = seite.leben!.buero, m = b.katalog.alle.values.firstWhere((m) => m.farben.length > 1 && b.freigespielt(m) && b.stehenVon(m) == 0);
              final (x, y) = b.plan.platzFuer(m, b.steht, x: 14, y: 4)!;
              b.stelle(m, x, y);
              t.state<EinrichtenSeiteState>(find.byType(EinrichtenSeite)).waehle(b.an(x, y)!);
            }
        }
        await warte(12);
        await t.runAsync(() async {
          final b = await (rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: name == 'pc' ? 1 : 2);
          File('build/bild/buero/${name}_$was${sprache == 'de' ? '' : '_$sprache'}.png')
            ..createSync(recursive: true)
            ..writeAsBytesSync((await b.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());
        });
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 12));
        debugDefaultTargetPlatformOverride = null;
      });
    }
  }
}
