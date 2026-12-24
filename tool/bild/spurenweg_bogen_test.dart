// Bildwerkstatt: „Deine Spuren“ aus der Auflösung eines Falls. Keine Behauptungen; nur zum Ansehen.
// Aufruf: AKTE=siegel GERAET=pc flutter test tool/bild/spurenweg_bogen_test.dart  →  build/bild/spurenweg_<akte>_<gerät>.png
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/party/spurenweg.dart';
import 'package:mordakte/stil/thema.dart';
import 'package:mordakte_core/mordakte_core.dart';

import '../../test/party_widgets/hilfe.dart';

const _geraete = {'hoch': Size(390, 1500), 'pc': Size(860, 900)};

void main() {
  testWidgets('Spurenweg', (t) async {
    await echteSchriften();
    final symbole = File('${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
    if (symbole.existsSync()) {
      await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(symbole.readAsBytesSync())))).load();
    }
    final akte = Platform.environment['AKTE'] ?? 'sendeschluss', geraet = Platform.environment['GERAET'] ?? 'pc';
    t.view.physicalSize = _geraete[geraet]! * 2;
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    final daten = akteDaten(akte), s = neueSitzung(daten: daten, rollen: 7, pfad: daten.kanon.pfade.first, solo: true);
    // Jede zweite Entscheidung daneben, damit beide Arten zu sehen sind.
    var nr = 0;
    for (var runde = 1; runde <= 3; runde++) {
      spieleBis(s, PartyPhase.entscheidungen, runde: runde);
      while (s.laufendeEntscheidung != null || s.zug != null) {
        if (s.zug == null) {
          final e = s.laufendeEntscheidung!, richtig = e.richtig[s.spiel.pfad]!;
          s.schlageVor((nr++).isEven ? s.optionen(e.id).firstWhere((o) => o.id != richtig).id : richtig);
          s.bestaetigen();
        }
        spieleZug(s);
      }
    }
    spieleBis(s, PartyPhase.aufloesung);
    final bild = GlobalKey();
    await t.pumpWidget(RepaintBoundary(
      key: bild,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: const Locale('de'),
        theme: buildMordakteTheme(akte: AkteStil.fuer(akte)),
        home: Scaffold(body: SingleChildScrollView(padding: const EdgeInsets.all(16), child: Spurenweg(sitzung: s))),
      ),
    ));
    await t.pump(const Duration(seconds: 1));
    await t.runAsync(() async {
      final b = await (bild.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: 1.5);
      final png = await b.toByteData(format: ui.ImageByteFormat.png);
      File('build/bild/spurenweg_${akte}_$geraet.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(png!.buffer.asUint8List());
      b.dispose();
    });
    await t.pumpWidget(const SizedBox());
    s.dispose();
  });
}
