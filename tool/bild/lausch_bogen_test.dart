// Bildwerkstatt: Belauschen mit Untertiteln und echter Bedienung, auf Handy und
// PC. Das Gespräch kommt aus einem SchleichPlan, wie ihn eine Akte schreibt.
// Aufruf: flutter test tool/bild/lausch_bogen_test.dart
//   →  build/bild/lausch_<gerät>_<schritt>.png
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/game/game_view.dart';
import 'package:mordakte/game/schleich_plan.dart';
import 'package:mordakte/game/szenen_erweiterung.dart';
import 'package:mordakte/handgriffe/lausch_tafel.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/stil/thema.dart';

import '../../test/game/probe_szene.dart';
import '../../test/party_widgets/hilfe.dart';
import '../../test/party_widgets/klasse_hilfe.dart';

const _geraete = {'hoch': Size(390, 844), 'quer': Size(844, 390), 'pc': Size(1440, 810)};

void main() {
  setUpAll(() async {
    await echteSchriften();
    final flutter = Platform.environment['FLUTTER_ROOT'];
    final symbole = File('$flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
    if (symbole.existsSync()) {
      await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(symbole.readAsBytesSync())))).load();
    }
  });

  for (final g in _geraete.entries) {
    if (Platform.environment['GERAET'] case final nur? when nur != g.key) continue;
    testWidgets('Lauschen ${g.key}', (t) async {
      t.view.physicalSize = g.value * 2;
      t.view.devicePixelRatio = 2;
      addTearDown(t.view.reset);
      final daten = klassenDaten('ravensmoor');
      final leute = daten.npcKennung.keys.take(2).toList();
      final szene = ProbeSzene(daten, start: (9.2, 12.8))
        ..leute = {for (final l in leute) daten.npcKennung[l]!: (3.5, 12.5)}
        ..beleuchtung = const SzenenLicht(dunkel: 0.5, taschenlampe: false);
      final plan = SchleichPlan.fromJson({
        'art': 'belauschen',
        'ort': [4.0, 12.0],
        'leute': leute,
        'saetze': [
          {'wer': leute[0], 'text': 'Der Brief muss heute Nacht noch verschwinden, hörst du?'},
          {'wer': leute[1], 'text': 'Er liegt längst nicht mehr dort, wo du denkst.'},
          {'wer': leute[0], 'text': 'Dann hat ihn jemand gefunden.'},
        ],
      });
      final gang = plan.baue(szene);
      final rahmen = GlobalKey();
      await t.pumpWidget(RepaintBoundary(
        key: rahmen,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          locale: const Locale('de'),
          supportedLocales: L.supportedLocales,
          localizationsDelegates: L.localizationsDelegates,
          theme: buildMordakteTheme(akte: AkteStil.fuer('ravensmoor')),
          home: Scaffold(
            body: Stack(children: [
              Positioned.fill(child: GameView(session: szene, umgebung: SzenenUmgebung.nacht)),
              Positioned.fill(child: LauschTafel(gang, nameVon: (id) => daten.szenario.suspectById[id]?.name.resolve() ?? id)),
            ]),
          ),
        ),
      ));
      Future<void> bild(String name) async {
        await t.runAsync(() async {
          final b = await (rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: 1.5);
          final png = await b.toByteData(format: ui.ImageByteFormat.png);
          File('build/bild/lausch_${g.key}_$name.png')
            ..createSync(recursive: true)
            ..writeAsBytesSync(png!.buffer.asUint8List());
          b.dispose();
        });
      }

      Future<void> lauf(double sekunden) async {
        for (var i = 0; i < sekunden * 20; i++) {
          await t.pump(const Duration(milliseconds: 50));
        }
      }

      await lauf(7);
      szene.schleiche(gang);
      await lauf(0.6);
      await bild('0fern');
      szene.versetze(4.4, 14.5);
      await lauf(2.2);
      await bild('1nah');
      await lauf(1.5);
      await bild('2weiter');
      szene.versetze(6.4, 12.2);
      await lauf(0.7);
      await bild('3gesehen');
      await lauf(3);
      await bild('4ende');
      await t.pumpWidget(const SizedBox());
      szene.dispose();
    });
  }
}
