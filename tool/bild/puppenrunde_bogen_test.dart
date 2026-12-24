// Bildwerkstatt: „Reihum der Dieb“ im Puppenhaus, zu dritt über ein Relais auf diesem Rechner. Keine Behauptungen;
// nur zum Ansehen, immer ein Gerät je Aufruf:
//   GERAET=handy SPRACHE=en flutter test tool/bild/puppenrunde_bogen_test.dart  →  build/bild/puppenrunde/
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/gemeinsam/lobby.dart';
import 'package:mordakte/ermittlung/gemeinsam/runde.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/l10n/sprache.dart' as app;
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/puppenhaus/gemeinsam/lage.dart';
import 'package:mordakte/puppenhaus/gemeinsam/seite.dart';
import 'package:mordakte/puppenhaus/haeuser.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test/geschichte/bank_hilfe.dart';
import '../../test/puppenhaus/runde_hilfe.dart';
import '../../test/schriften.dart';

const _geraete = {'handy': Size(390, 844), 'klein': Size(360, 700), 'pc': Size(1600, 900), 'laptop': Size(1280, 720)};

void main() {
  final name = Platform.environment['GERAET'] ?? 'handy', sprache = Platform.environment['SPRACHE'] ?? 'de';

  setUpAll(() async {
    app.sprache.value = sprache;
    await ladeSchriften();
    final symbole = File('${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
    await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(symbole.readAsBytesSync())))).load();
  });

  testWidgets(name, (t) async {
    SharedPreferences.setMockInitialValues({});
    t.view.physicalSize = _geraete[name]!;
    t.view.devicePixelRatio = 1;
    Map<String, Object?> lies(String datei) => (jsonDecode(File('content/puppenhaus/$datei.json').readAsStringSync()) as Map).cast();
    final welt = Puppenwelt.lies(lies('haeuser'), lies('naechte'));
    final rahmen = GlobalKey(), meta = MetaStore.memory()..name = 'Ben';
    final b = (await t.runAsync(() => Bankrunde.starten(
          ben: const LookDef(coat: '#4A5568', skin: '#E8BE96', hair: '#3A2A1E', gender: 'm'),
          gaeste: const [('Mira', LookDef(coat: '#7A3B4E', skin: '#E3B48C', hair: '#2B1B14', gender: 'w', hat: 'bun')), ('Ole', LookDef(coat: '#3F6B4E', skin: '#F0C9A4', hair: '#B07A3A', gender: 'm'))],
        )))!;
    final mira = Tischgast(b.gaeste[0].runde, welt), ole = Tischgast(b.gaeste[1].runde, welt);
    var nr = 0;

    Future<void> warte([int mal = 6]) async {
      for (var i = 0; i < mal; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
        await t.pump(const Duration(milliseconds: 250));
      }
    }

    Future<void> zeige(Widget seite) async {
      await t.pumpWidget(RepaintBoundary(
        key: rahmen,
        child: ChangeNotifierProvider.value(
          value: meta,
          child: MaterialApp(debugShowCheckedModeBanner: false, theme: buildMordakteTheme(), locale: Locale(sprache), supportedLocales: L.supportedLocales, localizationsDelegates: L.localizationsDelegates, home: seite),
        ),
      ));
      await warte();
    }

    Future<void> bild(String seite) async {
      await t.runAsync(() async {
        final b = await (rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: name == 'handy' || name == 'klein' ? 2 : 1);
        File('build/bild/puppenrunde/${name}_${sprache}_${(++nr).toString().padLeft(2, '0')}_$seite.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync((await b.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());
      });
      for (Object? f = t.takeException(); f != null; f = t.takeException()) {
        debugPrint('$name $seite: $f');
      }
    }

    Future<void> tippe(String key) async {
      final f = find.byKey(ValueKey(key));
      if (f.evaluate().isEmpty) return debugPrint('$name: $key fehlt');
      await t.ensureVisible(f);
      await t.pump(const Duration(milliseconds: 400));
      await t.tap(f, warnIfMissed: false);
      await warte(3);
    }

    await zeige(const GemeinsamSeite(ziel: RundenKapitel.puppenhaus));
    await bild('treffen');
    b.ben.beginne(RundenKapitel.spiel(RundenKapitel.puppenhaus));
    await warte(3);
    mira.setzDich();
    ole.setzDich();
    await zeige(const PuppenrundeSeite());
    mira.ziehe(['plan', welt.haeuser[4].naechte[9]]);
    await warte();
    await bild('planen');
    await planeNacht(t, 'theater');
    await warte();
    await bild('geplant');
    await tippe('plan-fertig');
    await warte(8);
    await bild('warten');
    ole.ziehe(['plan', welt.haeuser[5].naechte[4]]);
    await warte(8);

    // Zuerst Miras Nacht: Ben irrt sich einmal, Ole hat es zuerst.
    var n = mira.lage.jetzt.nacht;
    await bild('knobeln');
    await tippe('phaus-wer');
    await tippe('dieb-${(n.dieb + 1) % n.puppen}');
    await warte(8);
    ole.ziehe(const ['richtig', 0]);
    await warte();
    await bild('uhr');
    await tippe('phaus-weiter');
    await tippe('phaus-wer');
    await tippe('dieb-${n.dieb}');
    await warte(14);
    await bild('stand');
    await tippe('runde-weiter');
    await bild('bereit');
    for (final g in [mira, ole]) {
      g.ziehe(const ['weiter', 0]);
    }
    await warte(8);

    // Bens eigene Nacht.
    n = mira.lage.jetzt.nacht;
    mira.ziehe(['falsch', 1, (n.dieb + 1) % n.puppen]);
    ole.ziehe(['falsch', 1, (n.dieb + 2) % n.puppen]);
    await warte();
    mira.ziehe(const ['richtig', 1]);
    await warte();
    await bild('zusehen');
    ole.ziehe(const ['richtig', 1]);
    await warte();
    await tippe('runde-weiter');
    for (final g in [mira, ole]) {
      g.ziehe(const ['weiter', 1]);
    }
    await warte(8);
    n = mira.lage.jetzt.nacht;
    await tippe('phaus-wer');
    await tippe('dieb-${n.dieb}');
    await warte(12);
    await bild('geloest');
    mira.ziehe(const ['richtig', 2]);
    await warte();
    await tippe('runde-weiter');
    for (final g in [mira, ole]) {
      g.ziehe(const ['weiter', 2]);
    }
    await warte(10);
    if (mira.lage.phase != Diebesphase.ende) debugPrint('noch nicht zu Ende: ${mira.lage.phase}');
    await bild('ende');
    await t.pumpWidget(const SizedBox());
    await t.runAsync(b.schliessen);
  });
}
