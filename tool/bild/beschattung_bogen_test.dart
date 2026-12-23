// Bildwerkstatt: ein Beschattungsauftrag auf der Straße, mit seiner echten Oberfläche.
// Aufruf: AUFTRAG=mittwoch [GERAET=hoch|quer|pc] [ZEIT=20,60] [FOTO=1] flutter test tool/bild/beschattung_bogen_test.dart
//   →  build/bild/beschattung_<id>_<gerät>_<sekunde>.png, mit FOTO=1 auch der Sucher und der Abzug.
// ABSCHNITT=1 springt in einen späteren Abschnitt. Der Probespieler aus den Tests läuft mit.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show debugDefaultTargetPlatformOverride;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/beschattung/strasse.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/stil/thema.dart';

import '../../test/beschattung/hilfe.dart';
import '../../test/party_widgets/hilfe.dart';

const _geraete = {'hoch': Size(390, 844), 'quer': Size(844, 390), 'pc': Size(1440, 810)};

void main() {
  setUpAll(() async {
    await echteSchriften();
    final symbole = File('${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
    if (symbole.existsSync()) await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(symbole.readAsBytesSync())))).load();
  });

  final env = Platform.environment;
  final zeiten = (env['ZEIT'] ?? '14,40').split(',').map(double.parse).toList();
  final g = env['GERAET'] ?? 'quer', groesse = _geraete[g]!;
  for (final a in auftraege()) {
    if (!(env['AUFTRAG'] ?? 'mittwoch').split(',').contains(a.id)) continue;
    testWidgets('Beschattung ${a.id} $g', (t) async {
      if (g == 'pc') debugDefaultTargetPlatformOverride = TargetPlatform.linux;
      t.view.physicalSize = groesse * 2;
      t.view.devicePixelRatio = 2;
      addTearDown(t.view.reset);
      final rahmen = GlobalKey();
      final nr = int.parse(env['ABSCHNITT'] ?? '0');
      await t.pumpWidget(
        RepaintBoundary(
          key: rahmen,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            locale: const Locale('de'),
            localizationsDelegates: L.localizationsDelegates,
            supportedLocales: L.supportedLocales,
            theme: buildMordakteTheme(akte: AkteStil.fuer('strasse')),
            home: StrassenSpiel(
              auftrag: a,
              ab: nr,
              daten: (i) => stadtDaten(wetter: a.abschnitte[i].wetter ?? a.wetter, zeit: a.abschnitte[i].zeit ?? a.zeit),
              onFertig: (_) {},
              onRaus: () {},
            ),
          ),
        ),
      );
      final spiel = t.state<StrassenSpielState>(find.byType(StrassenSpiel));
      Future<void> bild(String name) async {
        await t.runAsync(() async {
          final b = await (rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: g == 'pc' ? 1 : 2);
          final png = await b.toByteData(format: ui.ImageByteFormat.png);
          Directory('build/bild').createSync(recursive: true);
          File('build/bild/beschattung_${a.id}_${g}_$name.png').writeAsBytesSync(png!.buffer.asUint8List());
          b.dispose();
        });
      }

      for (var i = 0; i < 10; i++) {
        await t.pump(const Duration(milliseconds: 50));
      }
      if (env['ANFANG'] != null) await bild('anfang');
      spiel.beginne();
      final k = spiel.karte;
      final probe = Probespieler.auf(k);
      for (final z in zeiten) {
        // Bis dahin spult der Ablauf vor, dann ein paar echte Bilder.
        probe.spiele(hoechstens: z - k.gang.zeit);
        k.setzeDetektiv(probe.x, probe.y, facing: probe.blick);
        for (var i = 0; i < 24; i++) {
          await t.pump(const Duration(milliseconds: 33));
        }
        await bild('${z.round()}');
        if (env['FOTO'] == null) continue;
        await t.tap(find.byKey(const ValueKey('kamera')));
        for (var i = 0; i < 4; i++) {
          await t.pump(const Duration(milliseconds: 33));
        }
        await bild('${z.round()}_sucher');
        final fertig = spiel.ausloesen();
        for (var i = 0; i < 6; i++) {
          await t.pump(const Duration(milliseconds: 16));
          await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
        }
        await t.runAsync(() => fertig);
        for (var i = 0; i < 12; i++) {
          await t.pump(const Duration(milliseconds: 33));
        }
        await bild('${z.round()}_abzug');
        if (k.aufnahmen.last.bild case final b?) {
          await t.runAsync(() async {
            final png = await b.toByteData(format: ui.ImageByteFormat.png);
            File('build/bild/beschattung_${a.id}_foto_${z.round()}.png').writeAsBytesSync(png!.buffer.asUint8List());
          });
        }
        await t.tap(find.byKey(const ValueKey('kamera-weg')));
        await t.pump(const Duration(milliseconds: 33));
      }
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 12));
      debugDefaultTargetPlatformOverride = null;
    });
  }
}
