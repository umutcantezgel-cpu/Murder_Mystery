// Bildwerkstatt: der Ohrenzeuge auf Handy und PC. Keine Behauptungen; nur zum Ansehen. Aufruf:
//   GERAET=handy SPRACHE=en NUR=uebersicht,band BAND=laden.6 flutter test --no-pub tool/bild/ohrenzeuge_bogen_test.dart  →  build/bild/ohrenzeuge/
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/l10n/sprache.dart' as app;
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/ohrenzeuge/band.dart';
import 'package:mordakte/ohrenzeuge/band_seite.dart';
import 'package:mordakte/ohrenzeuge/kisten.dart';
import 'package:mordakte/ohrenzeuge/ohrenzeuge_seite.dart';
import 'package:mordakte/ohrenzeuge/plan.dart';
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
    for (final was in const ['uebersicht', 'band']) {
      if (nur != null && !nur.contains(was)) continue;
      testWidgets('$name $was', (t) async {
        SharedPreferences.setMockInitialValues({});
        t.view.physicalSize = groesse;
        t.view.devicePixelRatio = 1;
        final rahmen = GlobalKey(), meta = MetaStore.memory();
        for (final (i, s) in const [3, 4, 2, 1, 3, 3].indexed) {
          meta.merkeBand('laden.${i + 1}', s, gold: s == 4);
        }
        Future<void> zeige(Widget seite) => t.pumpWidget(
              ChangeNotifierProvider.value(
                value: meta,
                child: RepaintBoundary(
                  key: rahmen,
                  child: MaterialApp(debugShowCheckedModeBanner: false, theme: buildMordakteTheme(), locale: Locale(sprache), localizationsDelegates: L.localizationsDelegates, supportedLocales: L.supportedLocales, home: AkteThema(akte: 'ohrenzeuge', child: seite)),
                ),
              ),
            );
        var nr = 0;
        Future<void> bild() async {
          for (var i = 0; i < 4; i++) {
            await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
            await t.pump(const Duration(milliseconds: 250));
          }
          await t.runAsync(() async {
            final b = await (rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: name == 'pc' || name == 'laptop' ? 1 : 2);
            File('build/bild/ohrenzeuge/${name}_${was}_${nr++}${sprache == 'de' ? '' : '_$sprache'}.png')
              ..createSync(recursive: true)
              ..writeAsBytesSync((await b.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());
          });
        }

        Future<void> tippe(String key) async {
          final f = find.byKey(ValueKey(key));
          if (f.evaluate().isEmpty) return debugPrint('$name $was: $key fehlt');
          await t.ensureVisible(f);
          await t.pump(const Duration(milliseconds: 300));
          await t.tap(f, warnIfMissed: false);
          await t.pump(const Duration(milliseconds: 300));
        }

        addTearDown(() {
          for (Object? f = t.takeException(); f != null; f = t.takeException()) {
            debugPrint('$name $was: $f');
          }
        });
        if (was == 'uebersicht') {
          await t.runAsync(Kisten.laden);
          await zeige(const OhrenzeugeSeite(zurueck: '/'));
          return bild();
        }
        final wahl = (Platform.environment['BAND'] ?? 'laden.6').split('.'), i = int.parse(wahl[1]) - 1;
        final k = Kisten.lies(File('content/ohrenzeuge/${wahl[0]}.txt').readAsStringSync(), Kisten.namen.indexOf(wahl[0])), b = k.baender[i], ton = Tonband(k, b);
        await zeige(BandSeite(kiste: k, band: b, titel: '${k.name.text}, Band ${i + 1}', kennung: 'x', vorweg: i == 0 ? k.vor : null, schluss: i == 5 ? k.nach : null, onWeiter: () {}, onZu: () {}));
        await bild();
        await tippe('schuh-${ton.spuren.firstOrNull?.person ?? k.leute.keys.first}');
        await bild();
        for (final (n, s) in ton.spuren.indexed) {
          if (!b.spuren) break;
          await tippe('schuh-${s.person}');
          await tippe('spur-$n');
        }
        await tippe('ohr-los');
        await t.pump(const Duration(milliseconds: 100));
        await bild();
        for (final (n, f) in b.fragen.indexed) {
          switch (f.art) {
            case Frageart.wahl:
              await tippe('antwort-$n-${f.richtig}');
            case Frageart.zahl:
              for (var z = 0; z < f.richtig; z++) {
                await tippe('mehr-$n');
              }
            case Frageart.reihe:
              for (var z = 0; z < f.antworten.length; z++) {
                await tippe('reihe-$n-$z');
              }
            case Frageart.stelle:
              await tippe('hier-$n');
            case Frageart.ort:
              final (c, r) = Raumplan.feld(f.ziel.$1, f.ziel.$2);
              await tippe('plan-$n-$c-$r');
            case Frageart.wort:
              for (final b in f.wort.split('')) {
                await tippe('klopf-$n-${b == 'J' ? 'I' : b}');
              }
          }
        }
        await bild();
        await tippe('ohr-pruefen');
        await bild();
        await zeige(BandSeite(key: const ValueKey('licht'), kiste: k, band: b, titel: '${k.name.text}, Band ${i + 1}', kennung: 'x', schluss: k.nach, onWeiter: () {}, onZu: () {}, licht: true));
        await bild();
      });
    }
  }
}
