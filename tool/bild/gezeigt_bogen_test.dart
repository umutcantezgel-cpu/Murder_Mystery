// Bildwerkstatt: das Ergebnisblatt der Gespräche, in denen jemand etwas herzeigt (Feld `fund`). Keine Behauptungen; nur zum Ansehen.
// Aufruf: AKTE=siegel GERAET=pc flutter test tool/bild/gezeigt_bogen_test.dart  →  build/bild/gezeigt_<akte>_<wahl>_<gerät>.png
// Ohne AKTE kommen alle Akten dran.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/party/bildschirme/npc_karte.dart';
import 'package:mordakte/party/daten.dart';
import 'package:mordakte/stil/thema.dart';

import '../../test/party_widgets/hilfe.dart';

const _geraete = {'hoch': Size(390, 844), 'pc': Size(1280, 720)};

void main() {
  testWidgets('Gezeigt', (t) async {
    await echteSchriften();
    final symbole = File('${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
    if (symbole.existsSync()) {
      await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(symbole.readAsBytesSync())))).load();
    }
    final geraet = Platform.environment['GERAET'] ?? 'pc', nur = Platform.environment['AKTE'];
    t.view
      ..devicePixelRatio = 1
      ..physicalSize = _geraete[geraet]!;
    addTearDown(t.view.reset);
    Map<String, Object?> lies(String pfad) => (jsonDecode(File(pfad).readAsStringSync()) as Map).cast();
    final akten = (lies('content/handgriffe/index.json')['akten']! as List).cast<String>();
    final bild = GlobalKey();
    for (final akte in akten.where((a) => nur == null || a == nur)) {
      final daten = PartyDaten.aus(
        (p) => lies('content/party/$akte/$p'),
        lies('content/scenarios/ravensmoor.json').cast<String, dynamic>(),
        fall: akte,
        basis: akte == 'schlosskeller' ? null : (p) => lies('content/party/basis-ui/$p'),
        handarbeit: lies('content/handgriffe/$akte.json'),
      );
      final s = neueSitzung(daten: daten, rollen: 7, pfad: daten.kanon.pfade.first, solo: true);
      for (final MapEntry(key: wahl, value: ziel) in daten.karte.ziele.entries) {
        if (ziel.person == null || s.gezeigt(wahl) == null) continue;
        await t.pumpWidget(RepaintBoundary(
          key: bild,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            locale: const Locale('de'),
            theme: buildMordakteTheme(akte: AkteStil.fuer(akte)),
            home: Scaffold(
              backgroundColor: const Color(0xFF2A2018),
              body: FundKarte(sitzung: s, ziel: ziel, funde: daten.karte.ermittlung.aufdecken(wahl, daten.kanon.pfade.first), onGelesen: () {}),
            ),
          ),
        ));
        for (var i = 0; i < 4; i++) {
          await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
          await t.pump(const Duration(milliseconds: 400));
        }
        await t.runAsync(() async {
          final b = await (bild.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: 1);
          final png = await b.toByteData(format: ui.ImageByteFormat.png);
          File('build/bild/gezeigt_${akte}_${wahl}_$geraet.png')
            ..createSync(recursive: true)
            ..writeAsBytesSync(png!.buffer.asUint8List());
        });
        await t.pumpWidget(const SizedBox());
      }
      s.dispose();
    }
  });
}
