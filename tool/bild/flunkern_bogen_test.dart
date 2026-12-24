// Bildwerkstatt: „Das glaube ich nicht“ im Gespräch allein, im Notizbuch und in der Auflösung. Keine Behauptungen; nur zum Ansehen.
// Aufruf: AKTE=siegel GERAET=pc flutter test tool/bild/flunkern_bogen_test.dart  →  build/bild/flunkern_<akte>_<gerät>_<seite>.png
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/party/bildschirme/solo_gespraeche.dart';
import 'package:mordakte/party/flunkerprobe.dart';
import 'package:mordakte/stil/thema.dart';
import 'package:mordakte_core/mordakte_core.dart';

import '../../test/party_widgets/hilfe.dart';

const _geraete = {'hoch': Size(390, 844), 'pc': Size(1280, 720)};

void main() {
  testWidgets('Flunkern', (t) async {
    await echteSchriften();
    final symbole = File('${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
    if (symbole.existsSync()) {
      await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(symbole.readAsBytesSync())))).load();
    }
    final akte = Platform.environment['AKTE'] ?? 'siegel', geraet = Platform.environment['GERAET'] ?? 'pc', groesse = _geraete[geraet]!;
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    final daten = akteDaten(akte), s = neueSitzung(daten: daten, rollen: 7, pfad: daten.kanon.pfade.first, solo: true);
    final bild = GlobalKey();
    Future<void> zeige(String seite, Widget kind, Size size, {Future<void> Function()? dann}) async {
      t.view.physicalSize = size * 2;
      await t.pumpWidget(RepaintBoundary(
        key: bild,
        child: MaterialApp(debugShowCheckedModeBanner: false, locale: const Locale('de'), theme: buildMordakteTheme(akte: AkteStil.fuer(akte)), home: Scaffold(body: kind)),
      ));
      await t.pump(const Duration(seconds: 1));
      await dann?.call();
      for (var i = 0; i < 4; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 120)));
        await t.pump(const Duration(milliseconds: 400));
      }
      await t.runAsync(() async {
        final b = await (bild.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: 1.5);
        final png = await b.toByteData(format: ui.ImageByteFormat.png);
        File('build/bild/flunkern_${akte}_${geraet}_$seite.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(png!.buffer.asUint8List());
      });
      await t.pumpWidget(const SizedBox());
    }

    spieleBis(s, PartyPhase.gespraeche, runde: 2);
    // Das zweite Gespräch, damit alle drei Knöpfe zu sehen sind.
    s.soloGespraechGelesen(s.soloPflicht.first.id);
    await zeige('gespraech', SoloGespraecheBildschirm(sitzung: s), groesse, dann: () async {
      await t.tap(find.byKey(const ValueKey('solo-zweifeln')));
      await t.pump();
    });
    await zeige(
      'notizbuch',
      SingleChildScrollView(padding: const EdgeInsets.all(16), child: Column(children: [for (final g in s.soloNotizen.take(3)) Padding(padding: const EdgeInsets.only(bottom: 12), child: BotSprechblase(sitzung: s, gespraech: g))])),
      Size(geraet == 'pc' ? 620 : 390, 900),
    );
    // Jede zweite Aussage angezweifelt.
    for (var runde = 1; runde <= 3; runde++) {
      if (runde > 1) spieleBis(s, PartyPhase.gespraeche, runde: runde);
      for (final (i, g) in s.soloPflicht.indexed) {
        s.soloGespraechGelesen(g.id);
        if (i.isEven && s.zweifelhaft(g)) s.zweifeln(g.id, an: true);
      }
      if (runde == 1) continue;
    }
    spieleBis(s, PartyPhase.aufloesung);
    await zeige('aufloesung', SingleChildScrollView(padding: const EdgeInsets.all(16), child: Flunkerprobe(sitzung: s)), Size(geraet == 'pc' ? 1160 : 390, geraet == 'pc' ? 760 : 1900));
    s.dispose();
  });
}
