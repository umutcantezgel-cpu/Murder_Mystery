// Bildwerkstatt: das Puppenhaus auf Handy und PC. Keine Behauptungen; nur zum Ansehen. Aufruf:
//   GERAET=handy SPRACHE=en NUR=start,uebersicht,nacht,schwer,planer flutter test tool/bild/puppenhaus_bogen_test.dart  →  build/bild/puppenhaus/
//   FILM=pralinen mit NUR=start: die Startseite mit einem anderen gewählten Plakat
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/app/app.dart';
import 'package:mordakte/app/app_state.dart';
import 'package:mordakte/detektei/detektei_seite.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/l10n/sprache.dart' as app;
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/puppenhaus/haeuser.dart';
import 'package:mordakte/puppenhaus/knobel_seite.dart';
import 'package:mordakte/puppenhaus/planer_seite.dart';
import 'package:mordakte/puppenhaus/puppenhaus_seite.dart';
import 'package:mordakte/puppenhaus/tage.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test/schriften.dart';

const _geraete = {'handy': Size(390, 844), 'klein': Size(360, 700), 'pc': Size(1600, 900), 'laptop': Size(1280, 720)};

void main() {
  final geraet = Platform.environment['GERAET']?.split(',') ?? const ['handy', 'pc'];
  final nur = Platform.environment['NUR']?.split(',');
  final sprache = Platform.environment['SPRACHE'] ?? 'de';

  setUpAll(() async {
    app.sprache.value = sprache;
    await ladeSchriften();
    final symbole = File('${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
    await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(symbole.readAsBytesSync())))).load();
  });

  for (final MapEntry(key: name, value: groesse) in _geraete.entries) {
    if (!geraet.contains(name)) continue;
    for (final was in const ['start', 'uebersicht', 'nacht', 'schwer', 'planer']) {
      if (nur != null && !nur.contains(was)) continue;
      testWidgets('$name $was', (t) async {
        SharedPreferences.setMockInitialValues({});
        t.view.physicalSize = groesse;
        t.view.devicePixelRatio = 1;
        final rahmen = GlobalKey(), meta = MetaStore.memory();
        Object? lies(String datei) => jsonDecode(File('content/puppenhaus/$datei.json').readAsStringSync());
        final welt = Puppenwelt.lies(lies('haeuser')! as Map<String, Object?>, lies('naechte')! as Map<String, Object?>, tage: lies('tage')! as List);
        for (var i = 0; i < 8; i++) {
          meta.merkeNacht('villa.$i', 1 + i % 3);
        }

        final heute = Nachtkalender.heute;
        for (var t = 1; t <= heute.day; t++) {
          if (t % 6 != 0 && t < heute.day) meta.merkeNacht(Nachtkalender.kennung(DateTime(heute.year, heute.month, t)), 1 + t % 3);
        }

        Future<void> zeige(Widget seite) => t.pumpWidget(
              ChangeNotifierProvider.value(
                value: meta,
                child: RepaintBoundary(
                  key: rahmen,
                  child: MaterialApp(debugShowCheckedModeBanner: false, theme: buildMordakteTheme(), locale: Locale(sprache), localizationsDelegates: L.localizationsDelegates, supportedLocales: L.supportedLocales, home: AkteThema(akte: 'puppenhaus', child: seite)),
                ),
              ),
            );
        var nr = 0;
        Future<void> bild() async {
          for (var i = 0; i < 6; i++) {
            await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
            await t.pump(const Duration(milliseconds: 250));
          }
          await t.runAsync(() async {
            final b = await (rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: name == 'pc' || name == 'laptop' ? 1 : 2);
            File('build/bild/puppenhaus/${name}_${was}_${nr++}${sprache == 'de' ? '' : '_$sprache'}.png')
              ..createSync(recursive: true)
              ..writeAsBytesSync((await b.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());
          });
        }

        Future<void> tippe(String key) async {
          final f = find.byKey(ValueKey(key));
          if (f.evaluate().isEmpty) return debugPrint('$name $was: $key fehlt');
          await t.ensureVisible(f);
          await t.pump(const Duration(milliseconds: 400));
          await t.tap(f, warnIfMissed: false);
          await t.pump(const Duration(milliseconds: 400));
        }

        addTearDown(() {
          for (Object? f = t.takeException(); f != null; f = t.takeException()) {
            debugPrint('$name $was: $f');
          }
        });
        switch (was) {
          case 'start':
            meta.name = 'Test';
            DetekteiSeite.zuletzt = Platform.environment['FILM'] ?? 'puppenhaus';
            await t.runAsync(DetekteiSeite.vorladen);
            await t.pumpWidget(RepaintBoundary(key: rahmen, child: MordakteApp(app: AppState(meta: meta, scenarios: const {}))));
            await bild();
          case 'uebersicht':
            await zeige(const PuppenhausSeite(zurueck: '/'));
            await bild();
            await tippe('tag-los');
            await bild();
          case 'nacht' || 'schwer':
            final h = welt.haeuser[was == 'nacht' ? 0 : 5], i = was == 'nacht' ? 0 : 15, n = welt.nacht(h.naechte[i])!;
            await zeige(KnobelSeite(welt: welt, nacht: n, titel: '${h.name} ${i + 1}', kennung: h.kennung(i), lernen: was == 'nacht', onWeiter: () {}, onZu: () {}));
            await bild();
            await tippe('phaus-tipp');
            await bild();
            await tippe('phaus-weiter');
            for (var z = 0; z < 4; z++) {
              await tippe('uhr-$z');
              for (var p = 0; p < n.puppen; p++) {
                await tippe('puppe-$p');
                await tippe('zimmer-${n.wege[p][z]}');
              }
              if (z == 1) await bild();
            }
            await bild();
            await tippe('phaus-wer');
            await bild();
            await tippe('dieb-${n.dieb}');
            await bild();
            await t.pump(const Duration(seconds: 3));
            await bild();
          case 'planer':
            await zeige(PlanerSeite(welt: welt, saat: 4, onProbe: (_) {}, onZu: () {}));
            await bild();
            await tippe('haus-theater');
            await bild();
            // Der Dieb geht den Weg, den man ihm mit WEG=3,5,4 vorgibt, und sagt, er sei in AUSREDE gewesen.
            for (final r in (Platform.environment['WEG'] ?? '3,5,4').split(',')) {
              await tippe('zimmer-$r');
            }
            await bild();
            await tippe('zimmer-${Platform.environment['AUSREDE'] ?? 1}');
            await bild();
        }
      });
    }
  }
}
