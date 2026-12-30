// Bildwerkstatt: die Anklage allein zu Fuß. Keine Behauptungen; nur zum Ansehen.
// Aufruf: AKTE=siegel GERAET=pc flutter test --no-pub tool/bild/anklage_bogen_test.dart  →  build/bild/anklage_<akte>_<gerät>_<bild>.png
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/game/game_view.dart';
import 'package:mordakte/party/bildschirme/anklage.dart';
import 'package:mordakte/party/umhoeren/anklagen.dart';
import 'package:mordakte/party/umhoeren/seite.dart';
import 'package:mordakte/stil/thema.dart';
import 'package:mordakte_core/mordakte_core.dart';

import '../../test/party_widgets/erzaehl_hilfe.dart';
import '../../test/party_widgets/hilfe.dart';

const _geraete = {'hoch': Size(390, 844), 'pc': Size(1536, 864)};

void main() {
  testWidgets('Anklage', (t) async {
    await echteSchriften();
    final symbole = File('${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
    if (symbole.existsSync()) {
      await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(symbole.readAsBytesSync())))).load();
    }
    Umhoeren.an = true;
    addTearDown(() => Umhoeren.an = false);
    final umgebung = Platform.environment;
    final akte = umgebung['AKTE'] ?? 'siegel', geraet = umgebung['GERAET'] ?? 'pc';
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = _geraete[geraet]!;
    addTearDown(t.view.reset);
    final daten = akteMitVorstellung(akte), s = neueSitzung(daten: daten, rollen: int.parse(umgebung['ROLLEN'] ?? '7'), pfad: daten.kanon.pfade.first, solo: true);
    spieleBis(s, PartyPhase.anklage);
    final bild = GlobalKey();
    Future<void> laeuft(double sekunden) async {
      for (var i = 0; i < sekunden * 20; i++) {
        await t.pump(const Duration(milliseconds: 50));
        if (i % 20 == 0) await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
      }
    }

    Future<void> foto(String name) => t.runAsync(() async {
      final b = await (bild.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage();
      final png = await b.toByteData(format: ui.ImageByteFormat.png);
      File('build/bild/anklage_${akte}_${geraet}_$name.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(png!.buffer.asUint8List());
    });

    await t.pumpWidget(RepaintBoundary(
      key: bild,
      child: MaterialApp(debugShowCheckedModeBanner: false, locale: const Locale('de'), theme: buildMordakteTheme(akte: AkteStil.fuer(akte)), home: Scaffold(body: AnklageBildschirm(sitzung: s))),
    ));
    await laeuft(1);
    await foto('0_vorher');
    await t.tap(find.byKey(const ValueKey('anklage-vortreten')));
    await laeuft(0.4);
    await foto('1_start');
    await laeuft(3);
    await foto('2_vorgetreten');
    final karte = t.widget<GameView>(find.byType(GameView)).session as AnklageKarte;
    final wer = s.kernverdaechtige[2], a = karte.aufstellung, ort = a.vorn[2] + a.nachVorn * 1.1;
    karte.setzeDetektiv(ort.dx, ort.dy);
    await laeuft(1.5);
    await foto('3_davor');
    karte.send(Interact(daten.npcKennung[wer]!));
    await laeuft(1.5);
    await foto('4_frage');
    await t.pumpWidget(const SizedBox());
    s.dispose();
    await t.pump(const Duration(seconds: 1));
  });
}
