// Bildwerkstatt: „Hör dich um“, die Gesprächsrunde allein zu Fuß. Keine Behauptungen; nur zum Ansehen.
// Aufruf: AKTE=siegel GERAET=pc RUNDE=1 flutter test --no-pub tool/bild/umhoeren_bogen_test.dart  →  build/bild/umhoeren_<akte>_<gerät>_<bild>.png
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/game/game_view.dart';
import 'package:mordakte/party/umhoeren/karte.dart';
import 'package:mordakte/party/umhoeren/seite.dart';
import 'package:mordakte/stil/thema.dart';
import 'package:mordakte_core/mordakte_core.dart';

import '../../test/party_widgets/erzaehl_hilfe.dart';
import '../../test/party_widgets/hilfe.dart';

const _geraete = {'hoch': Size(390, 844), 'pc': Size(1536, 864)};

void main() {
  testWidgets('Umhören', (t) async {
    await echteSchriften();
    final symbole = File('${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
    if (symbole.existsSync()) {
      await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(symbole.readAsBytesSync())))).load();
    }
    final umgebung = Platform.environment;
    final akte = umgebung['AKTE'] ?? 'siegel', geraet = umgebung['GERAET'] ?? 'pc', groesse = _geraete[geraet]!;
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = groesse;
    addTearDown(t.view.reset);
    final daten = akteMitVorstellung(akte), s = neueSitzung(daten: daten, rollen: int.parse(umgebung['ROLLEN'] ?? '7'), pfad: daten.kanon.pfade.first, solo: true);
    spieleBis(s, PartyPhase.gespraeche, runde: int.parse(umgebung['RUNDE'] ?? '1'));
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
      File('build/bild/umhoeren_${akte}_${geraet}_$name.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(png!.buffer.asUint8List());
    });

    await t.pumpWidget(RepaintBoundary(
      key: bild,
      child: MaterialApp(debugShowCheckedModeBanner: false, locale: const Locale('de'), theme: buildMordakteTheme(akte: AkteStil.fuer(akte)), home: Scaffold(body: Umhoeren(sitzung: s, onNacheinander: () {}))),
    ));
    await laeuft(2);
    await foto('1_start');
    final karte = t.widget<GameView>(find.byType(GameView)).session as UmhoerKarte;
    for (final g in karte.gerade) {
      debugPrint('${g.pflicht ? 'NACHT ' : 'rand  '} ${g.wer} > ${g.partner ?? g.gespraech.anrede}');
    }
    // Neben das erste Paar stellen: Fetzen sind zu hören.
    final erstes = karte.gerade.first, orte = {for (final n in karte.figurenAnsicht().npcs) n.id: (n.x, n.y)};
    final (x, y) = orte[daten.npcKennung[erstes.wer]]!;
    for (final (dx, dy) in const [(1.4, 1.4), (0.0, 1.8), (1.8, 0.0), (-1.4, -1.4), (-1.8, 0.0), (0.0, -1.8), (1.0, 1.0)]) {
      if (!karte.raster.canStand(x + dx, y + dy, 0.28) || karte.raster.roomAtPos(x + dx, y + dy)?.id != karte.raster.roomAtPos(x, y)?.id) continue;
      karte.setzeDetektiv(x + dx, y + dy);
      break;
    }
    await laeuft(3);
    await foto('2_nah');
    karte.send(Interact(daten.npcKennung[erstes.wer]!));
    await laeuft(2);
    await foto('3_gespraech');
    await t.tap(find.byKey(const ValueKey('umhoeren-gehoert')));
    await laeuft(1.2);
    await foto('4_auseinander');
    await laeuft(6);
    await foto('5_danach');
    // Alles Wichtige der Reihe nach.
    for (var i = 0; i < 40 && !s.kannWeiter; i++) {
      karte.send(Interact(daten.npcKennung[karte.gerade.firstWhere((g) => g.pflicht).wer]!));
      await t.pump(const Duration(milliseconds: 50));
      await t.tap(find.byKey(const ValueKey('umhoeren-gehoert')));
      await laeuft(0.3);
    }
    await laeuft(1.5);
    await foto('6_genug');
    if (find.byKey(const ValueKey('umhoeren-weiter')).evaluate().isNotEmpty) {
      await t.tap(find.byKey(const ValueKey('umhoeren-weiter')));
      await laeuft(5);
      await foto('7_weiter');
    }
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 1));
    s.dispose();
  });
}
